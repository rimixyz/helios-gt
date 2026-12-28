// Helios GT - Entities Fragment Shader (vertex-hoisted sky + single inversesqrt!)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/space.glsl"
#include "/lib/sky.glsl"

uniform sampler2D gtexture;
uniform float alphaTestRef;
uniform vec4 entityColor;
uniform int entityId;
uniform float wetness;
uniform float nightVision;
uniform float blindness;
uniform float darknessFactor;
uniform float frameTimeCounter;
uniform float far;
uniform int isEyeInWater;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
uniform ivec2 eyeBrightnessSmooth;
uniform vec3 cameraPosition;
uniform vec3 fogColor;

#if defined(DIM_OVERWORLD) && defined(ENABLE_SHADOWS)
uniform sampler2DShadow shadowtex0;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
#endif

#ifdef DIM_NETHER
in vec3 vNetherLight;
in vec4 vNetherFog;
#endif

#ifdef DIM_END
uniform float endFlashIntensity;
in vec4 vEndLight;
#endif

#define HELIOS_USE_SHADOW_SAMPLER
#include "/lib/lighting.glsl"

in vec2 texCoord;
in vec2 lmCoord;
in vec4 vertColor;
in vec3 playerPos;
in vec3 worldNormal;

#ifdef DIM_OVERWORLD
flat in vec3 vSunDir;
flat in vec3 vLightDir;
flat in vec3 vDirectCol;
flat in vec3 vZenithCol;
flat in vec3 vHorizonCol;
flat in vec4 vSkyParams;
#endif

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 tex = texture(gtexture, texCoord) * vertColor;
    if (tex.a < alphaTestRef) discard;

    tex.rgb = mix(tex.rgb, entityColor.rgb, entityColor.a);
    vec3 albedoLinear = toLinear(tex.rgb);

    vec3 wNorm     = safeNormalize(worldNormal, vec3(0.0, 1.0, 0.0));
    float distSq   = dot(playerPos, playerPos);
    float invDist  = (distSq > 1e-8) ? inversesqrt(distSq) : 1.0;
    float dist     = distSq * invDist;
    vec3  worldDir = (distSq > 1e-8) ? (playerPos * invDist) : vec3(0.0, 0.0, -1.0);
    bool isEmissiveEnt = (entityId == 10100);

    #ifdef DIM_OVERWORLD
        SkyTime st;
        st.sunDir    = vSunDir;
        st.moonDir   = -vSunDir;
        st.lightDir  = vLightDir;
        st.sunHeight = vSkyParams.x;
        st.dayAmt    = vSkyParams.y;
        st.nightAmt  = 1.0 - smoothstep(-0.18, 0.06, st.sunHeight);
        st.sunsetAmt = vSkyParams.z;
        st.rainAmt   = vSkyParams.w;

        vec3 lit;
        if (isEmissiveEnt) {
            lit = albedoLinear * 2.2;
        } else {
            float shadowVis = 1.0;
            #ifdef ENABLE_SHADOWS
                shadowVis = sampleShadowMap(shadowtex0, playerPos, dist, wNorm, st.lightDir, gl_FragCoord.xy, lmCoord.y, false, false);
            #else
                shadowVis = smoothstep(0.55, 0.94, lmCoord.y);
            #endif
            lit = shadeOverworldSurface(
                albedoLinear, wNorm, playerPos, worldDir, lmCoord, 1.0,
                shadowVis, 0, st.lightDir, vDirectCol,
                vZenithCol, vHorizonCol, st.dayAmt, st.rainAmt,
                heldBlockLightValue, heldBlockLightValue2,
                wetness * 0.35, nightVision, frameTimeCounter
            );
            lit = mix(lit, toLinear(entityColor.rgb) * 1.8, entityColor.a * 0.65);
        }
        float eyeSky = float(eyeBrightnessSmooth.y) / 240.0;
        lit = applyOverworldFog(lit, playerPos, dist, worldDir, st, vHorizonCol, far, isEyeInWater, eyeSky, nightVision, blindness, darknessFactor);
        fragColor = vec4(sanitizeHDR(lit), tex.a);
    #elif defined(DIM_NETHER)
        vec3 lit = albedoLinear * 2.2;
        if (!isEmissiveEnt) {
            vec3 local = computeArtificialLight(lmCoord.x, playerPos, wNorm,
                                               heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
            lit = albedoLinear * (vNetherLight + local);
        }
        lit = mix(lit, toLinear(entityColor.rgb) * 1.6, entityColor.a * 0.65);
        fragColor = vec4(sanitizeHDR(lit * vNetherFog.a + vNetherFog.rgb), tex.a);
    #else
        vec3 lit = albedoLinear * 2.2;
        if (!isEmissiveEnt) {
            // Keep torch falloff per pixel on large models. Emissive entities skip the rim.
            vec3 local = computeArtificialLight(lmCoord.x, playerPos, wNorm,
                                               heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
            lit = albedoLinear * (vEndLight.rgb + local);
            lit += vec3(0.030, 0.014, 0.077) * vEndLight.a;
        }
        lit = mix(lit, toLinear(entityColor.rgb) * 1.6, entityColor.a * 0.65);
        lit = applyEndFog(lit, dist, far, endFlashIntensity, blindness, darknessFactor);
        fragColor = vec4(sanitizeHDR(lit), tex.a);
    #endif
}
