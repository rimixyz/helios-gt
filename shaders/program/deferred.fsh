// Fast Sky draws into the background before terrain. The deferred
// variant fills only uncovered pixels and preserves custom skyboxes.

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#ifdef HELIOS_SKY_FIRST
flat in vec3 vSunDisc;
flat in vec3 vHaloTint;
flat in vec3 vRimTint;
flat in vec3 vHaloScale;
#if CLOUD_STYLE == 1
flat in vec2 vCloudOrigin;
flat in vec4 vCloudRamp;
#endif
flat in float vUnderground;
#endif
#include "/lib/sky.glsl"

#ifndef HELIOS_SKY_FIRST
uniform sampler2D colortex0;
uniform sampler2D depthtex0;
#endif

uniform float nightVision;
uniform float blindness;
uniform float darknessFactor;
uniform float frameTimeCounter;
uniform int isEyeInWater;
uniform ivec2 eyeBrightnessSmooth;
uniform vec3 cameraPosition;
uniform vec3 fogColor;
#ifdef DIM_END
uniform float endFlashIntensity;
#endif

in vec2 texCoord;
in vec3 vWorldRay;
#ifdef DIM_OVERWORLD
flat in vec3 vSunDir;
flat in vec3 vMoonDir;
flat in vec3 vLightDir;
flat in vec3 vZenithCol;
flat in vec3 vHorizonCol;
flat in vec3 vCloudLit;
flat in vec3 vCloudDark;
flat in vec4 vSkyParams;
#endif

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 outColor;

void main() {
    #ifndef HELIOS_SKY_FIRST
    float depth = texelFetch(depthtex0, ivec2(gl_FragCoord.xy), 0).r;

    // Terrain / solid / entity pixel: immediate fast passthrough with zero sky ALU!
    if (depth < 0.99999) {
        outColor = vec4(texelFetch(colortex0, ivec2(gl_FragCoord.xy), 0).rgb, 1.0);
        return;
    }

    // Preserve any custom skybox mod/resourcepack drawn via gbuffers_skytextured
    vec3 existing = sanitizeHDR(texelFetch(colortex0, ivec2(gl_FragCoord.xy), 0).rgb);
    if (dot(existing, existing) > 1e-5) {
        outColor = vec4(existing, 1.0);
        return;
    }

    #endif
    vec3 worldDir = normalize(vWorldRay);

    #if defined(HELIOS_SKY_FIRST) && defined(FAST_SKY)
    // Skip celestial lighting below the horizon and night effects in daylight.
    if (isEyeInWater == 0 && max(blindness, darknessFactor) < 0.001) {
        if (worldDir.y <= -0.12) {
            vec3 low = vHorizonCol * (1.0 - 0.62 * saturate(-worldDir.y * 3.5));
            if (vUnderground > 0.0) {
                vec3 cave = vec3(0.004, 0.005, 0.008) * (CAVE_BRIGHTNESS / 0.08);
                low = mix(low, cave, vUnderground * smoothstep(0.0, 0.20, -worldDir.y));
            }
            outColor = vec4(low, 1.0);
            return;
        }
        // Between the lower cutoff and the horizon we only need the
        // gradient, the attenuated solar halo and the underground fade.
        if (vSkyParams.x >= 0.06 && worldDir.y < 0.0) {
            float y = worldDir.y;
            vec3 color = mix(vHorizonCol, vHorizonCol * 0.38, saturate(-y * 3.5));
            if (vSkyParams.w < 0.87) {
                float sc = saturate(dot(worldDir, vSunDir));
                if (sc > 0.0) color += daylightDiscAndHalo(sc, 1.0) * smoothstep(-0.12, -0.02, y);
            }
            if (vUnderground > 0.0) {
                vec3 cave = vec3(0.004, 0.005, 0.008) * (CAVE_BRIGHTNESS / 0.08);
                color = mix(color, cave, vUnderground * smoothstep(0.0, 0.20, -y));
            }
            outColor = vec4(color, 1.0);
            return;
        }
        // Above the horizon on a fully dark night, both star visibility
        // and the moon's horizon fade are one. Twilight takes the full path.
        if (vSkyParams.x <= -0.18 && worldDir.y >= 0.02) {
            float h = pow3(1.0 - saturate(worldDir.y));
            vec3 color = mix(vZenithCol, vHorizonCol, h);
            float storm = saturate(thunderStrength) * vSkyParams.w;
            float moonVis = (1.0 - vSkyParams.w * 0.94) * (1.0 - storm);
            float moonDiscVis = saturate(1.0 - vSkyParams.w * 1.45);
            float moonCos = dot(worldDir, vMoonDir);
            if (moonCos > 0.0 && moonVis > 0.001) color += moonHaloLight(moonCos, moonVis);
            SkyTime moon = SkyTime(vSunDir, vMoonDir, vLightDir, vSkyParams.x, vSkyParams.y, 1.0, vSkyParams.z, vSkyParams.w);
            color += computeStars(worldDir, moon, frameTimeCounter);
            if (moonDiscVis > 0.001) color += moonDiscLight(worldDir, moonCos, moonDiscVis, 1.0);
            #if CLOUD_STYLE == 1
            vec4 clouds = computeClouds2D(worldDir, moon, vCloudLit, vCloudDark, vHorizonCol, cameraPosition, frameTimeCounter, false);
            color = mix(color, clouds.rgb, clouds.a);
            #endif
            outColor = vec4(color, 1.0);
            return;
        }
        if (vSkyParams.x >= 0.06 && vSkyParams.w >= 0.87) {
            float up = saturate(worldDir.y);
            float h = pow3(1.0 - up);
            vec3 color = mix(vZenithCol, vHorizonCol, h);
            #if CLOUD_STYLE == 1
            if (worldDir.y > 0.015) {
                vec2 p = (vCloudOrigin + worldDir.xz * (0.126 / (worldDir.y + 0.075))) * 14.0;
                vec2 detail = mat2(2.96, 2.22, -2.22, 2.96) * p + vec2(17.6, 32.2);
                float shape = filteredNoise(p);
                float fine = textureLod(noisetex, detail / float(noiseTextureResolution), 0.0).r;
                float t = saturate((mix(shape, fine, 0.32) - vCloudRamp.x) * vCloudRamp.y);
                if (t > 0.0) {
                    float density = t * t * (3.0 - 2.0 * t);
                    vec3 cloud = vCloudDark + vCloudLit * (shape * 0.47 + fine * 0.32);
                    float alpha = density * smoothstep(0.015, 0.21, worldDir.y) * vCloudRamp.z;
                    color = mix(color, mix(cloud, vHorizonCol, h * vCloudRamp.w), alpha);
                }
            }
            #endif
            outColor = vec4(color, 1.0);
            return;
        }
        if (vSkyParams.x >= 0.06) {
            float h = pow3(1.0 - worldDir.y);
            float sc = saturate(dot(worldDir, vSunDir));
            vec3 color = mix(vZenithCol, vHorizonCol, h);
            if (sc > 0.0) color += daylightDiscAndHalo(sc, h);
            #if CLOUD_STYLE == 1
            SkyTime day = SkyTime(vSunDir, vMoonDir, vLightDir, vSkyParams.x, vSkyParams.y, 0.0, vSkyParams.z, vSkyParams.w);
            vec4 clouds = computeClouds2D(worldDir, day, vCloudLit, vCloudDark, vHorizonCol, cameraPosition, frameTimeCounter, false);
            color = mix(color, clouds.rgb, clouds.a);
            #endif
            outColor = vec4(color, 1.0);
            return;
        }
    }
    #endif
    vec3 sky;
    #ifdef DIM_OVERWORLD
        SkyTime st;
        st.sunDir    = vSunDir;
        st.moonDir   = vMoonDir;
        st.lightDir  = vLightDir;
        st.sunHeight = vSkyParams.x;
        st.dayAmt    = vSkyParams.y;
        st.nightAmt  = 1.0 - smoothstep(-0.18, 0.06, st.sunHeight);
        st.sunsetAmt = vSkyParams.z;
        st.rainAmt   = vSkyParams.w;

        if (isEyeInWater == 1) {
            float eyeSky = smoothstep(0.02, 0.35, float(eyeBrightnessSmooth.y) / 240.0);
            vec3 caveUw = vec3(0.005, 0.012, 0.020) * (CAVE_BRIGHTNESS / 0.08) + vec3(0.18, 0.32, 0.42) * nightVision;
            sky = mix(caveUw, getUnderwaterFogColor(st, nightVision), eyeSky);
        } else if (isEyeInWater == 2) {
            sky = vec3(1.1, 0.26, 0.04);
        } else if (isEyeInWater == 3) {
            sky = vec3(0.65, 0.72, 0.82);
        } else {
            sky = computeOverworldSky(worldDir, st, vZenithCol, vHorizonCol, vCloudLit, vCloudDark, cameraPosition, frameTimeCounter, true, true);
            // A skylight reading describes the camera, not the sky visible through
            // a cave exit. Only hide the unloaded void *below* the horizon.
            if (worldDir.y < 0.0) {
                #ifdef HELIOS_SKY_FIRST
                float underground = vUnderground;
                #else
                float underground = 1.0 - smoothstep(0.02, 0.35, float(eyeBrightnessSmooth.y) / 240.0);
                #endif
                vec3 caveBg = vec3(0.004, 0.005, 0.008) * (CAVE_BRIGHTNESS / 0.08);
                sky = mix(sky, caveBg, underground * smoothstep(0.0, 0.20, -worldDir.y));
            }
        }
    #elif defined(DIM_NETHER)
        sky = computeNetherSky(worldDir, toLinear(fogColor));
    #else
        sky = computeEndSky(worldDir, frameTimeCounter, endFlashIntensity);
    #endif

    float darkEffect = max(blindness, darknessFactor);
    if (darkEffect > 0.001) {
        sky = mix(sky, vec3(0.004, 0.004, 0.008), saturate(darkEffect));
    }

    outColor = vec4(max(sky, vec3(0.0)), 1.0);
}
