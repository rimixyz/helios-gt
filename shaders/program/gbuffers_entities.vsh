// Helios GT - Entities Vertex Shader (hoists SkyTime & sky colors!)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"

uniform float rainStrength;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelViewInverse;

out vec2 texCoord;
out vec2 lmCoord;
out vec4 vertColor;
out vec3 playerPos;
out vec3 worldNormal;

#ifdef DIM_OVERWORLD
flat out vec3 vSunDir;
flat out vec3 vLightDir;
flat out vec3 vDirectCol;
flat out vec3 vZenithCol;
flat out vec3 vHorizonCol;
flat out vec4 vSkyParams;
#endif

#ifdef DIM_NETHER
uniform vec3 fogColor;
uniform float nightVision;
uniform float far;
uniform float blindness;
uniform float darknessFactor;
out vec3 vNetherLight;
out vec4 vNetherFog;
uniform vec3 cameraPosition;
uniform int isEyeInWater;
#endif

#ifdef DIM_END
#include "/lib/lighting.glsl"
uniform float nightVision;
uniform float endFlashIntensity;
out vec4 vEndLight;
#endif

void main() {
    texCoord  = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmCoord   = decodeLightmapUV((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy);
    vertColor = gl_Color;

    vec4 vPos   = gl_ModelViewMatrix * gl_Vertex;
    playerPos   = (gbufferModelViewInverse * vPos).xyz;
    vec3 vNorm  = safeNormalize(gl_NormalMatrix * gl_Normal, vec3(0.0, 1.0, 0.0));
    worldNormal = safeNormalize(mat3(gbufferModelViewInverse) * vNorm, vec3(0.0, 1.0, 0.0));

    #ifdef DIM_OVERWORLD
        SkyTime st  = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        vSunDir     = st.sunDir;
        vLightDir   = st.lightDir;
        vDirectCol  = getSunLightColor(st) + getMoonLightColor(st);
        vZenithCol  = getZenithColor(st);
        vHorizonCol = getHorizonColor(st);
        vSkyParams  = vec4(st.sunHeight, st.dayAmt, st.sunsetAmt, st.rainAmt);
    #endif

    #ifdef DIM_NETHER
        vec3 haze = netherHaze(fogColor);
        vNetherFog = netherMist(playerPos, cameraPosition.y, far, haze, isEyeInWater, max(blindness, darknessFactor));
        vNetherLight = netherIrradiance(worldNormal, 1.0, lmCoord.x, haze, nightVision);
        // Pick up the biome color on grazing edges, without a screen outline.
        float rim = 1.0 - saturate(abs(dot(vNorm, safeNormalize(vPos.xyz, vNorm))));
        vNetherFog.rgb += haze * (0.13 * rim * rim * vNetherFog.a);
    #endif

    #ifdef DIM_END
        // Reuse the face normal in view space to light only grazing angles.
        float facing = dot(vNorm, safeNormalize(vPos.xyz, vNorm));
        float rim = 1.0 - saturate(abs(facing));
        vEndLight.rgb = endIrradiance(worldNormal, 1.0, nightVision, endFlashIntensity);
        vEndLight.a = rim * rim;
    #endif
    gl_Position = gl_ProjectionMatrix * vPos;
}
