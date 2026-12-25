// Helios GT - Vanilla Clouds Vertex Shader (hoists SkyTime & cloud colors!)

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
out vec3 worldNormal;
#ifdef DIM_OVERWORLD
flat out vec3 vLightDir;
flat out vec3 vCloudLit;
flat out vec3 vCloudDark;
#endif

void main() {
    texCoord    = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vertColor   = gl_Color;
    vec4 vPos   = gl_ModelViewMatrix * gl_Vertex;
    playerPos   = (gbufferModelViewInverse * vPos).xyz;
    vec3 vNorm  = safeNormalize(gl_NormalMatrix * gl_Normal, vec3(0.0, 1.0, 0.0));
    worldNormal = safeNormalize(mat3(gbufferModelViewInverse) * vNorm, vec3(0.0, 1.0, 0.0));

    #ifdef DIM_OVERWORLD
        SkyTime st = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        vLightDir  = st.lightDir;

        float storm = saturate(thunderStrength) * st.rainAmt;
        vec3 litDay    = vec3(1.18, 1.15, 1.10);
        vec3 darkDay   = vec3(0.45, 0.54, 0.72);
        vec3 litSunset = vec3(1.85, 0.80, 0.36);
        vec3 darkSunset= vec3(0.24, 0.18, 0.34);
        vec3 litNight  = vec3(0.016, 0.024, 0.048) * NIGHT_BRIGHTNESS;
        vec3 darkNight = vec3(0.004, 0.007, 0.015) * NIGHT_BRIGHTNESS;
        float rainNight = mix(1.0, 0.12 * NIGHT_BRIGHTNESS, st.nightAmt);
        vec3 litRain   = vec3(0.18, 0.21, 0.25) * mix(1.0, 0.45, storm) * rainNight;
        vec3 darkRain  = vec3(0.055, 0.066, 0.085) * mix(1.0, 0.40, storm) * rainNight;

        vec3 cLit  = mix(litNight, litDay, st.dayAmt);
        vec3 cDark = mix(darkNight, darkDay, st.dayAmt);
        cLit  = mix(cLit,  litSunset,  st.sunsetAmt * 0.88);
        cDark = mix(cDark, darkSunset, st.sunsetAmt * 0.85);
        vCloudLit  = mix(cLit,  litRain,  st.rainAmt * 0.96) * CLOUD_BRIGHTNESS;
        vCloudDark = mix(cDark, darkRain, st.rainAmt * 0.96) * CLOUD_BRIGHTNESS;
    #endif

    gl_Position = gl_ProjectionMatrix * vPos;
}
