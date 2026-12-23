// Helios GT - Deferred Sky Pass Vertex Shader
// Hoists world ray, SkyTime, sky colors & cloud colors ONCE per fullscreen quad!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/space.glsl"
#include "/lib/sky.glsl"

uniform float rainStrength;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjectionInverse;

out vec2 texCoord;
out vec3 vWorldRay;
#ifdef DIM_OVERWORLD
flat out vec3 vSunDir;
flat out vec3 vMoonDir;
flat out vec3 vLightDir;
flat out vec3 vZenithCol;
flat out vec3 vHorizonCol;
flat out vec3 vCloudLit;
flat out vec3 vCloudDark;
flat out vec4 vSkyParams; // x=sunHeight, y=dayAmt, z=sunsetAmt, w=rainAmt
#endif

void main() {
    texCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;

    // Far-plane projection inverse has constant w across quad -> exact linear world-ray interpolation!
    // Eliminates mat4*vec4 + 3 divides + mat3*vec3 on ~400k sky pixels/frame!
    vec3 farView = screenToView(vec3(texCoord, 1.0), gbufferProjectionInverse);
    vWorldRay = mat3(gbufferModelViewInverse) * farView;

    #ifdef DIM_OVERWORLD
        SkyTime st  = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        vSunDir     = st.sunDir;
        vMoonDir    = st.moonDir;
        vLightDir   = st.lightDir;
        vZenithCol  = getZenithColor(st);
        vHorizonCol = getHorizonColor(st);
        getCloudColors(st, vCloudLit, vCloudDark);
        vSkyParams  = vec4(st.sunHeight, st.dayAmt, st.sunsetAmt, st.rainAmt);
    #endif

    gl_Position = gl_ProjectionMatrix * (gl_ModelViewMatrix * gl_Vertex);
}
