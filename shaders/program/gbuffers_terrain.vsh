// Helios GT - Terrain Vertex Shader (Solid & Cutout)
// Hoists SkyTime & sky/sun colors to flat outs -> saves ~45 ALU ops/pixel on GT 710!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"

in vec4 mc_Entity;
in vec2 mc_midTexCoord;

uniform float frameTimeCounter;
uniform float rainStrength;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;

out vec2 texCoord;
out vec2 lmCoord;
out vec3 tintColor;
out float vanillaAO;
out vec3 playerPos;
out vec3 worldNormal;
flat out int matId;

#ifdef DIM_OVERWORLD
flat out vec3 vSunDir;
flat out vec3 vLightDir;
flat out vec3 vDirectCol;
flat out vec3 vZenithCol;
flat out vec3 vHorizonCol;
flat out vec4 vSkyParams; // x=sunHeight, y=dayAmt, z=sunsetAmt, w=rainAmt
#endif

void main() {
    texCoord  = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmCoord   = decodeLightmapUV((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy);
    tintColor = gl_Color.rgb;
    vanillaAO = gl_Color.a;

    matId = int(mc_Entity.x + 0.5);

    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    vec3 pPos    = mat3(gbufferModelViewInverse) * viewPos.xyz + gbufferModelViewInverse[3].xyz;

    #if defined(WAVING_FOLIAGE) && !defined(TERRAIN_SOLID)
    float waveWeight = 0.0;
    if (matId == 10002) {
        waveWeight = 0.60;
    } else if ((matId == 10003 || matId == 10004) && gl_MultiTexCoord0.y < mc_midTexCoord.y) {
        waveWeight = 1.00;
    } else if (matId == 10006) {
        waveWeight = (gl_MultiTexCoord0.y < mc_midTexCoord.y) ? 1.45 : 1.00;
    }
    if (waveWeight > 0.0) {
        vec3 wPos = pPos + cameraPosition;
        float t = frameTimeCounter * 2.2;
        float amp = 0.070 * waveWeight;
        pPos.x += sin(t + wPos.x * 0.7 + wPos.z * 0.5 + wPos.y * 0.4) * amp;
        pPos.z += cos(t * 0.85 + wPos.z * 0.8 + wPos.x * 0.4) * amp * 0.8;
        viewPos = gbufferModelView * vec4(pPos, 1.0);
    }
    #endif

    // Terrain chunks are axis-aligned (only translated): gl_Normal is already world-space!
    // Eliminates 2x mat3*vec3 + 2x inversesqrt on millions of jungle leaf vertices per frame!
    playerPos   = pPos;
    worldNormal = gl_Normal;

    #ifdef DIM_OVERWORLD
        SkyTime st  = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        vSunDir     = st.sunDir;
        vLightDir   = st.lightDir;
        vDirectCol  = getSunLightColor(st) + getMoonLightColor(st);
        vZenithCol  = getZenithColor(st);
        vHorizonCol = getHorizonColor(st);
        vSkyParams  = vec4(st.sunHeight, st.dayAmt, st.sunsetAmt, st.rainAmt);
    #endif

    gl_Position = gl_ProjectionMatrix * viewPos;
}
