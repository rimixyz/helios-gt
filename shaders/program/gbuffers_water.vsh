#ifdef IRIS_FEATURE_CUSTOM_IMAGES
#extension GL_ARB_shader_image_load_store : enable
#endif
// Helios GT - Water & Translucent Blocks Vertex Shader (hoists SkyTime to flat outs)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"
#include "/lib/lamps.glsl"
#include "/lib/lamp_grid.glsl"

#ifdef HELIOS_LAMP_FIELD
uniform vec3 cameraPosition;
#ifndef HELIOS_FAST_WATER
out vec3 vLampTint;
#endif
#endif

#ifdef HELIOS_FAST_WATER
#if defined(ENABLE_SHADOWS) && !defined(PIXELATED_SHADOWS)
#define HELIOS_USE_SHADOW_SAMPLER
#define HELIOS_SHADOW_VERTEX
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
out vec3 vWaterShadow;
#endif
uniform float frameTimeCounter;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
out vec3 vWaterLight;
flat out vec3 vWaterFill;
flat out vec3 vWaterTint;
#include "/lib/lighting.glsl"
#endif

in vec4 mc_Entity;

uniform float rainStrength;
uniform int isEyeInWater;
uniform float nightVision;
uniform ivec2 eyeBrightnessSmooth;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelViewInverse;

out vec2 texCoord;
out vec2 lmCoord;
out vec4 vertColor;
out vec3 viewPos;
out vec3 playerPos;
out vec3 worldNormal;
flat out int matId;

#ifdef DIM_OVERWORLD
flat out vec3 vSunDir;
flat out vec3 vLightDir;
flat out vec3 vDirectCol;
flat out vec3 vZenithCol;
flat out vec3 vHorizonCol;
flat out vec3 vCloudLit;
flat out vec3 vCloudDark;
flat out vec4 vSkyParams;
#endif

#ifdef DIM_END
uniform vec3 endFlashPosition;
flat out vec3 vEndFlashDir;
#endif

void main() {
    #ifdef DIM_END
    vEndFlashDir = safeNormalize(mat3(gbufferModelViewInverse) * endFlashPosition, vec3(0.0));
    #endif
    texCoord  = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmCoord   = decodeLightmapUV((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy);
    vertColor = gl_Color;
    matId     = int(mc_Entity.x + 0.5);

    vec4 vPos   = gl_ModelViewMatrix * gl_Vertex;
    viewPos     = vPos.xyz;
    // Terrain/water chunks are axis-aligned: gl_Normal is already world-space!
    playerPos   = mat3(gbufferModelViewInverse) * vPos.xyz + gbufferModelViewInverse[3].xyz;
    worldNormal = gl_Normal;

    #ifdef DIM_OVERWORLD
        SkyTime st  = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        vSunDir     = st.sunDir;
        vLightDir   = st.lightDir;
        vDirectCol  = getSunLightColor(st) + getMoonLightColor(st);
        vZenithCol  = getZenithColor(st);
        vHorizonCol = getHorizonColor(st);
        getCloudColors(st, vCloudLit, vCloudDark);
        // Water needs no atlas color. Carry its absorption and scattering
        // through the original color interpolator, leaving glass untouched.
        if (matId == 10001) {
            if (isEyeInWater == 1) {
                vertColor = waterMedium(st, float(eyeBrightnessSmooth.y) / 240.0, nightVision);
            } else {
                vec3 tileTint = gl_Color.rgb;
                // Bright turquoise also has a high green channel.
                float marsh = smoothstep(-0.15, 0.025, tileTint.g - tileTint.b)
                            * (1.0 - smoothstep(0.53, 0.80, tileTint.g));
                float reef = smoothstep(0.48, 0.84, tileTint.g) * (1.0 - marsh);
                vec3 body = mix(vec3(0.045, 0.27, 0.36), toLinear(tileTint) * vec3(0.24, 0.50, 0.56), 0.35);
                body = mix(body, vec3(0.124, 0.225, 0.076), marsh);
                body += vec3(-0.018, 0.065, -0.010) * reef;
                vertColor = vec4(body, (0.28 / WATER_CLARITY) * (1.0 + 0.80 * marsh - 0.27 * reef));
            }
        }
        #if defined(HELIOS_LAMP_FIELD) && !defined(HELIOS_FAST_WATER)
        vLampTint = lmCoord.x > 0.05 ? nearbyTint(playerPos, cameraPosition) : fireTint;
        #endif
        #ifdef HELIOS_FAST_WATER
        vWaterFill = mix(vZenithCol, vHorizonCol, 0.5) * 0.42;
        vWaterTint = mix(vDirectCol, vDirectCol * vec3(1.08, 0.98, 0.90), st.sunsetAmt) * (1.0 - st.rainAmt * 0.92);
        // Flip cloud belly/break shading smoothly during rain at zero fragment cost.
        vec3 lowCol  = mix(vCloudDark, vCloudLit,  st.rainAmt);
        vec3 highCol = mix(vCloudLit,  vCloudDark, st.rainAmt);
        vCloudDark = lowCol;
        vCloudLit  = highCol;
        vWaterLight = vec3(0.0);
        if (lmCoord.x > 0.0
            #ifdef HANDHELD_LIGHT
            || max(heldBlockLightValue, heldBlockLightValue2) > 0
            #endif
        ) {
            vec3 tint = fireTint;
            #ifdef HELIOS_LAMP_FIELD
            if (lmCoord.x > 0.05) tint = nearbyTint(playerPos, cameraPosition);
            #endif
            vWaterLight = localLighting(lmCoord.x, tint, playerPos, worldNormal,
                heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
        }
        #ifdef HELIOS_SHADOW_VERTEX
        vec3 n = safeNormalize(worldNormal, vec3(0.0, 1.0, 0.0));
        vWaterShadow = projectCaster(playerPos, min(length(playerPos), shadowFadeEnd),
                                     n, vLightDir, dot(n, vLightDir), true);
        #endif
        #endif
        vSkyParams  = vec4(st.sunHeight, st.dayAmt, st.sunsetAmt, st.rainAmt);
    #endif

    gl_Position = gl_ProjectionMatrix * vPos;
}
