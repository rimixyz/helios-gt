// Helios GT - Spider/Enderman/Dragon Emissive Eyes Vertex Shader (hoists SkyTime!)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"

uniform float rainStrength;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelViewInverse;

out vec2 texCoord;
out vec4 vertColor;
out vec3 playerPos;
#ifdef DIM_OVERWORLD
flat out vec3 vSunDir;
flat out vec3 vHorizonCol;
flat out vec4 vSkyParams;
#endif

void main() {
    texCoord  = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vertColor = gl_Color;
    vec4 vPos = gl_ModelViewMatrix * gl_Vertex;
    playerPos = (gbufferModelViewInverse * vPos).xyz;

    #ifdef DIM_OVERWORLD
        SkyTime st  = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        vSunDir     = st.sunDir;
        vHorizonCol = getHorizonColor(st);
        vSkyParams  = vec4(st.sunHeight, st.dayAmt, st.sunsetAmt, st.rainAmt);
    #endif

    gl_Position = gl_ProjectionMatrix * vPos;
}
