// Helios GT - Terrain Fragment Shader (Solid Early-Z path + Cutout path)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/space.glsl"
#include "/lib/sky.glsl"

uniform sampler2D gtexture;
#ifndef TERRAIN_SOLID
uniform float alphaTestRef;
#endif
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
in vec3 vShadowCoord;
#ifdef PIXELATED_SHADOWS
in vec2 vShadowGrid;
#endif
#endif

#ifdef DIM_NETHER
in vec3 vNetherLight;
in vec4 vNetherFog;
#endif

#ifdef DIM_END
uniform float endFlashIntensity;
in vec3 vEndLight;
#endif

#if defined(HELIOS_LAMP_FIELD) && !defined(HELIOS_VERTEX_LIGHT)
#define HELIOS_SURFACE_TINT
in vec3 vLampTint;
#endif
#ifdef HELIOS_VERTEX_LIGHT
in float vNight;
#endif
#define HELIOS_USE_SHADOW_SAMPLER
#include "/lib/lighting.glsl"

in vec2 texCoord;
in vec2 lmCoord;
in vec3 tintColor;
in float vanillaAO;
in vec3 playerPos;
#ifdef HELIOS_VERTEX_LIGHT
flat in vec3 worldNormal;
#else
in vec3 worldNormal;
#endif
flat in int matId;

#ifdef HELIOS_VERTEX_LIGHT
in vec3 vAmbient;
in vec3 vSunFlux;
flat in vec3 vLightDir;
flat in float vDay;
#ifdef HELIOS_VERTEX_FOG
in vec4 vFog;
#else
flat in vec3 vHorizonCol;
flat in vec2 vSunTime;
flat in float vFogStartSq;
uniform float rainStrength;
#endif
#elif defined(DIM_OVERWORLD)
flat in vec3 vSunDir;
flat in vec3 vLightDir;
in vec3 vDirectCol;
flat in vec3 vZenithCol;
flat in vec3 vHorizonCol;
flat in vec4 vSkyParams;
#endif

#if defined(DIM_OVERWORLD) && defined(ENABLE_SHADOWS)
#ifdef PIXELATED_SHADOWS
// Snap the lookup to the center of the world-space pixel on this face.
// Use the same triangle for position and depth, including on angled leaves.
vec3 pixelShadowCoord() {
    vec2 d = 0.5 - fract(vShadowGrid);
    vec2 dx = dFdx(vShadowGrid);
    vec2 dy = dFdy(vShadowGrid);
    float det = dx.x * dy.y - dy.x * dx.y;
    vec2 stepXY = d.x * vec2(dy.y, -dx.y) + d.y * vec2(-dy.x, dx.x);
    stepXY *= abs(det) > 1e-10 ? 1.0 / det : 0.0;
    return vShadowCoord + dFdx(vShadowCoord) * stepXY.x + dFdy(vShadowCoord) * stepXY.y;
}
#endif

float terrainShadow(vec3 coord, float fade) {
    vec3 edge = abs(coord - 0.5);
    bool outside = max(edge.x, edge.y) >= 0.498 || edge.z >= 0.4999;
    return filterProjectedShadow(shadowtex0, coord, outside, fade, gl_FragCoord.xy, lmCoord.y, false);
}
#endif

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    #if defined(DIM_OVERWORLD) && defined(ENABLE_SHADOWS)
        #ifdef PIXELATED_SHADOWS
        // Screen derivatives must be evaluated before alpha discard.
        vec3 lookup = pixelShadowCoord();
        #else
        vec3 lookup = vShadowCoord;
        #endif
    #endif
    vec4 tex = texture(gtexture, texCoord);
    #if !defined(TERRAIN_SOLID) && !defined(HELIOS_VERTEX_FOG)
    if (tex.a < alphaTestRef) discard;
    #endif

    #ifdef HELIOS_VERTEX_LIGHT
    vec3 wNorm = worldNormal;
    #else
    vec3 albedoLinear = toLinear(tex.rgb * tintColor);
    vec3 wNorm = safeNormalize(worldNormal, vec3(0.0, 1.0, 0.0));
    #endif

    // Single inversesqrt computes BOTH dist & worldDir (zero duplicate sqrt in shadow/fog!)
    float distSq   = dot(playerPos, playerPos);
    #if defined(DIM_OVERWORLD) && !defined(HELIOS_VERTEX_LIGHT)
        // Exact near-field path for stone and other ordinary blocks in
        // enclosed rooms. Preserve handheld light, block light and vanilla AO.
        // The regular path still handles emissives, fog and status effects.
        if (lmCoord.y <= 0.0 && matId < 10005 && distSq <= 256.0 &&
            distSq < 0.49 * far * far && isEyeInWater == 0 &&
            max(blindness, darknessFactor) < 0.001) {
            float ao = mix(0.35, 1.0, saturate(vanillaAO));
            vec3 base = caveAmbient(wNorm.y * 0.5 + 0.5, 1.0 - 0.1 * abs(wNorm.x), nightVision);
            vec3 warm = computeArtificialLight(lmCoord.x, playerPos, wNorm,
                heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
            fragColor = vec4(albedoLinear * (base * ao + warm * mix(0.75, 1.0, ao)), 1.0);
            return;
        }
    #endif
    float invDist  = inversesqrt(max(distSq, 1e-8));
    float dist     = distSq * invDist;
    vec3  worldDir = playerPos * invDist;

    #ifdef HELIOS_VERTEX_LIGHT
        #ifdef ENABLE_SHADOWS
            // Sun flux is already zero on unlit faces. At the far edge,
            // terrainShadow fades to the same lightmap estimate.
            #ifdef TERRAIN_SOLID
            const float minimumFlux = 0.0001 * SHADOW_STRENGTH;
            #else
            const float minimumFlux = 0.0001;
            #endif
            float vis = distantSunVisibility(lmCoord.y);
            if (distSq < shadowFadeEnd * shadowFadeEnd && vSunFlux.g > minimumFlux)
                vis = terrainShadow(lookup, shadowFadeSquared(distSq));
        #else
            float vis = smoothstep(0.60, 0.94, lmCoord.y);
        #endif
        #ifdef TERRAIN_SOLID
        vec3 irradiance = vAmbient + vSunFlux * vis;
        #else
        vec3 irradiance = vAmbient + vSunFlux * mix(1.0, vis, SHADOW_STRENGTH);
        #endif
        // Let the atlas read and the independent shadow lookup overlap.
        vec3 albedoLinear = toLinear(tex.rgb * tintColor);
        #ifdef HELIOS_VERTEX_FOG
        // Overlap the atlas fetch with the shadow lookup. Only covered texels
        // need the night tint, emission and fog below.
        if (tex.a >= alphaTestRef)
        #endif
        {
            vec3 lit = albedoLinear * irradiance;
            if (vNight > 0.0 || matId >= 10010) {
                if (vNight > 0.0) {
                    vec3 surface = mix(albedoLinear, luma(albedoLinear) * vec3(0.88, 0.96, 1.12), vNight);
                    lit = surface * irradiance;
                }
                lit = applyEmission(lit, albedoLinear, matId);
            }
            #ifdef HELIOS_VERTEX_FOG
            lit = lit * vFog.a + vFog.rgb;
            #else
            if (distSq > vFogStartSq) {
                float eyeSky = float(eyeBrightnessSmooth.y) / 240.0;
                SkyTime st;
                st.dayAmt = vDay;
                st.nightAmt = 1.0 - vDay;
                st.sunsetAmt = vSunTime.x;
                st.rainAmt = rainStrength;
                st.lightDir = vLightDir;
                st.sunDir = vLightDir * (vSunTime.y >= 0.0 ? 1.0 : -1.0);
                st.moonDir = -st.sunDir;
                st.sunHeight = vSunTime.y;
                // At up to 4/240 skylight, airFogLayer's eyeSky is exactly zero.
                // Keep its cave falloff and border fade, skipping solar scattering.
                if (eyeBrightnessSmooth.y <= 4 && vFogStartSq >= 0.0) {
                    float amount = 0.0;
                    #ifdef ATMOSPHERIC_FOG
                    float height = 1.0 / (1.0 + max(playerPos.y + 8.0, 0.0) * 0.018);
                    float density = (0.00145 + vSunTime.x * 0.0018) * FOG_DENSITY;
                    float fx = max(dist - 16.0, 0.0) * density * mix(0.65, 1.30, height);
                    amount = (1.0 - 1.0 / (1.0 + fx + 0.55 * fx * fx)) * 0.32;
                    #endif
                    #ifdef BORDER_FOG
                    amount = max(amount, smoothstep(far * 0.70, far * 0.98, dist));
                    #endif
                    lit = mix(lit, vec3(0.004, 0.005, 0.008) * (CAVE_BRIGHTNESS / 0.08), amount);
                } else if (vFogStartSq >= 0.0) {
                    vec4 layer = airFogLayer(playerPos, dist, worldDir, st, vHorizonCol, far, eyeSky);
                    lit = lit * layer.a + layer.rgb;
                } else if (isEyeInWater == 1) {
                    vec4 layer = submergedLayer(vec4(vHorizonCol, vSunTime.x), dist, worldDir.y, max(blindness, darknessFactor));
                    lit = lit * layer.a + layer.rgb;
                } else {
                    lit = applyOverworldFog(lit, playerPos, dist, worldDir, st, vHorizonCol, far, isEyeInWater, eyeSky, nightVision, blindness, darknessFactor);
                }
            }
            #endif
            fragColor = vec4(max(lit, vec3(0.0)), 1.0);
            return;
        }
        #ifdef HELIOS_VERTEX_FOG
        discard;
        #endif
    #elif defined(DIM_OVERWORLD)
        SkyTime st;
        st.sunDir    = vSunDir;
        st.moonDir   = -vSunDir;
        st.lightDir  = vLightDir;
        st.sunHeight = vSkyParams.x;
        st.dayAmt    = vSkyParams.y;
        st.nightAmt  = 1.0 - vSkyParams.y;
        st.sunsetAmt = vSkyParams.z;
        st.rainAmt   = vSkyParams.w;

        float shadowVis;
        #ifdef ENABLE_SHADOWS
            #ifdef TERRAIN_SOLID
            const bool allowShadowBackface = false;
            #else
            // Keep backlit plants, but only test leaf backs when facing the sun.
            bool isLeaves = (matId == 10002);
            bool isPlant  = (matId == 10003 || matId == 10004 || matId == 10006 || matId == 10007);
            bool allowShadowBackface = isPlant || (isLeaves && dot(worldDir, st.lightDir) > 0.18);
            if (isLeaves && dist > shadowDistance * 0.65) {
                shadowVis = smoothstep(0.55, 0.92, lmCoord.y);
            } else
            #endif
            if (lmCoord.y <= 0.14 || (!allowShadowBackface && dot(wNorm, st.lightDir) <= 0.015)) {
                shadowVis = 0.0;
            } else if (dist >= shadowFadeEnd) {
                shadowVis = distantSunVisibility(lmCoord.y);
            } else {
                shadowVis = terrainShadow(lookup, shadowFade(dist));
            }
        #else
            shadowVis = smoothstep(0.55, 0.94, lmCoord.y);
        #endif

        vec3 lit = shadeOverworldSurface(
            albedoLinear, wNorm, playerPos, worldDir, lmCoord, vanillaAO,
            shadowVis, matId, st.lightDir, vDirectCol, vZenithCol, vHorizonCol,
            st.dayAmt, st.rainAmt, heldBlockLightValue, heldBlockLightValue2,
            wetness, nightVision, frameTimeCounter
        );

        float eyeSky = float(eyeBrightnessSmooth.y) / 240.0;
        lit = applyOverworldFog(lit, playerPos, dist, worldDir, st, vHorizonCol, far, isEyeInWater, eyeSky, nightVision, blindness, darknessFactor);
        fragColor = vec4(max(lit, vec3(0.0)), 1.0);
    #elif defined(DIM_NETHER)
        vec3 irradiance = vNetherLight;
        #ifndef FAST_TERRAIN
        irradiance += computeArtificialLight(lmCoord.x, playerPos, wNorm,
                                            heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
        #endif
        vec3 lit = netherEmission(albedoLinear * irradiance, albedoLinear, matId);
        fragColor = vec4(lit * vNetherFog.a + vNetherFog.rgb, 1.0);
    #else
        vec3 irradiance = vEndLight;
        #ifndef FAST_TERRAIN
        irradiance += computeArtificialLight(lmCoord.x, playerPos, wNorm,
                                            heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
        #endif
        vec3 lit = albedoLinear * irradiance;
        if (isLamp(matId)) lit = lampEmission(lit, albedoLinear, matId);
        lit = applyEndFog(lit, dist, far, endFlashIntensity, blindness, darknessFactor);
        fragColor = vec4(max(lit, vec3(0.0)), 1.0);
    #endif
}
