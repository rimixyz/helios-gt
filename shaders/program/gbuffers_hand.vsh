// Helios GT - First-Person Hand & Held Items Vertex Shader
// Hoists SkyTime, sky colors AND constant above-head shadow lookup out of ~120k hand pixels/frame!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/space.glsl"
#include "/lib/sky.glsl"

uniform float rainStrength;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform vec3 cameraPosition;
uniform mat4 gbufferModelViewInverse;

#if defined(DIM_OVERWORLD) && defined(ENABLE_SHADOWS)
uniform sampler2DShadow shadowtex0;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
#endif

#define HELIOS_USE_SHADOW_SAMPLER
#include "/lib/lighting.glsl"

out vec2 texCoord;
out vec2 lmCoord;
out vec4 vertColor;
out vec3 worldNormal;

#ifdef DIM_OVERWORLD
flat out vec3 vLightDir;
flat out vec3 vDirectCol;
flat out vec3 vZenithCol;
flat out vec3 vHorizonCol;
flat out vec2 vDayRain;
flat out float vHandShadow;
#endif

void main() {
    texCoord  = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmCoord   = decodeLightmapUV((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy);
    vertColor = gl_Color;

    vec3 vNorm  = safeNormalize(gl_NormalMatrix * gl_Normal, vec3(0.0, 1.0, 0.0));
    worldNormal = safeNormalize(mat3(gbufferModelViewInverse) * vNorm, vec3(0.0, 1.0, 0.0));

    #ifdef DIM_OVERWORLD
        SkyTime st  = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        vLightDir   = st.lightDir;
        vDirectCol  = getSunLightColor(st) + getMoonLightColor(st);
        vZenithCol  = getZenithColor(st);
        vHorizonCol = getHorizonColor(st);
        vDayRain    = vec2(st.dayAmt, st.rainAmt);

        float shadowVis = smoothstep(0.55, 0.94, lmCoord.y);
        #ifdef ENABLE_SHADOWS
            float s = sampleShadowMap(shadowtex0, vec3(0.0, 0.45, 0.0), 0.45, vec3(0.0, 1.0, 0.0), st.lightDir, vec2(0.0), lmCoord.y, true, true);
            shadowVis = mix(shadowVis, s, 0.75);
        #endif
        vHandShadow = shadowVis;
    #endif

    gl_Position = gl_ProjectionMatrix * (gl_ModelViewMatrix * gl_Vertex);
}
