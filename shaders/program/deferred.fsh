// Helios GT - Deferred Sky Pass Fragment Shader
// Renders complete gapless sky + clouds + stars ONLY on visible sky pixels (depth >= 0.99999)!
// World ray, SkyTime, sky colors & cloud colors all hoisted in deferred.vsh!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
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
    vec3 worldDir = safeNormalize(vWorldRay, vec3(0.0, 0.0, -1.0));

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
                float underground = 1.0 - smoothstep(0.02, 0.35, float(eyeBrightnessSmooth.y) / 240.0);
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
