// Helios GT - Water & Translucent Blocks Vertex Shader (hoists SkyTime to flat outs)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"

in vec4 mc_Entity;

uniform float rainStrength;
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

void main() {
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
        vSkyParams  = vec4(st.sunHeight, st.dayAmt, st.sunsetAmt, st.rainAmt);
    #endif

    gl_Position = gl_ProjectionMatrix * vPos;
}
