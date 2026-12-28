// Fast Sky draws into the background before terrain. The deferred
// variant fills only uncovered pixels and preserves custom skyboxes.

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#if defined(HELIOS_SKY_FIRST) && defined(DIM_OVERWORLD)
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
flat in vec3 vEndFlashDir;
#endif

in vec2 texCoord;
in vec3 vWorldRay;
#ifdef DIM_NETHER
flat in vec3 vNetherHaze;
#endif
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

#if defined(DIM_OVERWORLD) && defined(HELIOS_SKY_FIRST) && defined(FAST_SKY) && CLOUD_STYLE == 1
#define HELIOS_CLOUD_PREFETCH
#endif
#include "/lib/sky.glsl"
#ifdef DIM_END
#include "/lib/end_sky.glsl"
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

    #ifndef DIM_END
    // Both End sky programs discard vanilla sky geometry, so skip this read there.
    // Preserve any custom skybox mod/resourcepack drawn via gbuffers_skytextured
    vec3 existing = sanitizeHDR(texelFetch(colortex0, ivec2(gl_FragCoord.xy), 0).rgb);
    if (dot(existing, existing) > 1e-5) {
        outColor = vec4(existing, 1.0);
        return;
    }
    #endif
    #endif
    vec3 worldDir = normalize(vWorldRay);

    #if defined(DIM_OVERWORLD) && defined(HELIOS_SKY_FIRST) && defined(FAST_SKY)
    // Skip celestial lighting below the horizon and night effects in daylight.
    if (isEyeInWater == 0 && max(blindness, darknessFactor) < 0.001) {
        // No stars or clouds below the horizon. Outside twilight only
        // the sun or the moon can contribute to the narrow rim.
        float y = worldDir.y;
        if (y <= -0.12 || (y < 0.0 && (vSkyParams.x >= 0.06 || vSkyParams.x <= -0.18))) {
            vec3 color = vHorizonCol * (1.0 - 0.62 * saturate(-y * 3.5));
            if (y > -0.12) {
                float fade = smoothstep(-0.12, -0.02, y);
                if (vSkyParams.x <= -0.18) {
                    float m = dot(worldDir, vMoonDir);
                    float storm = saturate(thunderStrength) * vSkyParams.w;
                    float vis = fade * (1.0 - vSkyParams.w * 0.94) * (1.0 - storm);
                    if (vis > 0.001 && m > 0.0) color += moonHaloLight(m, vis);
                } else if (vSkyParams.w < 0.87) {
                    float sc = saturate(dot(worldDir, vSunDir));
                    if (sc > 0.0) color += daylightDiscAndHalo(sc, 1.0) * fade;
                }
            }
            if (vUnderground > 0.0) {
                vec3 cave = vec3(0.004, 0.005, 0.008) * (CAVE_BRIGHTNESS / 0.08);
                color = mix(color, cave, vUnderground * smoothstep(0.0, 0.20, -y));
            }
            outColor = vec4(color, 1.0);
            return;
        }
        // At night the sunlit rim vanishes. Keep star and moon fades intact.
        if (worldDir.y >= 0.02 && vSkyParams.x <= -0.18) {
            #if CLOUD_STYLE == 1
            vec2 samples = cloudSamples(worldDir);
            #endif
            float h = pow3(1.0 - saturate(worldDir.y));
            vec3 color = mix(vZenithCol, vHorizonCol, h);
            float storm = saturate(thunderStrength) * vSkyParams.w;
            float moonVis = (1.0 - vSkyParams.w * 0.94) * (1.0 - storm);
            float moonDiscVis = saturate(1.0 - vSkyParams.w * 1.45);
            float moonCos = dot(worldDir, vMoonDir);
            if (moonVis > 0.001) color += moonHaloLight(moonCos, moonVis);
            SkyTime moon = SkyTime(vSunDir, vMoonDir, vLightDir, vSkyParams.x, vSkyParams.y, 1.0, vSkyParams.z, vSkyParams.w);
            color += computeStars(worldDir, moon, frameTimeCounter);
            if (moonCos > 0.9989 && moonDiscVis > 0.001) color += moonDiscLight(worldDir, moonCos, moonDiscVis, 1.0);
            #if CLOUD_STYLE == 1
            color = blendSkyClouds(color, samples, worldDir.y, h, 0.0);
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
                color = blendSkyClouds(color, cloudSamples(worldDir), worldDir.y, h, 0.0);
            }
            #endif
            outColor = vec4(color, 1.0);
            return;
        }
        if (vSkyParams.x >= 0.06) {
            #if CLOUD_STYLE == 1
            vec2 samples = cloudSamples(worldDir);
            #endif
            float h = pow3(1.0 - worldDir.y);
            float sc = saturate(dot(worldDir, vSunDir));
            vec3 color = mix(vZenithCol, vHorizonCol, h);
            color += daylightDiscAndHalo(sc, h);
            #if CLOUD_STYLE == 1
            color = blendSkyClouds(color, samples, worldDir.y, h, sc);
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
            sky = waterHaze(vHorizonCol, worldDir.y);
            // Light through the surface dies away under cloud cover.
            float sun = saturate(dot(st.sunDir, worldDir));
            float halo = sqr(sqr(sqr(sun))) * st.dayAmt * (1.0 - st.rainAmt);
            sky += vHorizonCol * halo * (1.85 * saturate(3.0 * worldDir.y));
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
        sky = isEyeInWater == 2 ? netherLavaFog : netherBackdrop(vNetherHaze, worldDir.y);
    #else
        sky = computeEndSky(worldDir, frameTimeCounter, endFlashIntensity, vEndFlashDir);
    #endif

    float darkEffect = max(blindness, darknessFactor);
    if (darkEffect > 0.001) {
        #ifdef DIM_NETHER
        sky = mix(sky, vec3(0.004, 0.002, 0.002), saturate(darkEffect));
        #else
        sky = mix(sky, vec3(0.004, 0.004, 0.008), saturate(darkEffect));
        #endif
    }

    outColor = vec4(max(sky, vec3(0.0)), 1.0);
}
