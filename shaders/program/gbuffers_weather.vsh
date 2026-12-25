// Helios GT - Rain & Snow Weather Vertex Shader (hoists SkyTime & lighting!)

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
#ifdef DIM_OVERWORLD
flat out vec3 vSkyLit;
out float vWeatherAlpha;
#endif

void main() {
    texCoord  = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmCoord   = decodeLightmapUV((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy);
    vertColor = gl_Color;

    vec4 vPos = gl_ModelViewMatrix * gl_Vertex;
    playerPos = (gbufferModelViewInverse * vPos).xyz;

    #ifdef DIM_OVERWORLD
        SkyTime st = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        float storm = saturate(thunderStrength) * st.rainAmt;
        vec3 baseSky = mix(getZenithColor(st), getHorizonColor(st), 0.65) * 0.95
                     + (getSunLightColor(st) + getMoonLightColor(st)) * 0.18;
        // Keep rain streaks crisp and readable against dark overcast clouds and rainy nights.
        vec3 rainSheen = vec3(0.18, 0.21, 0.26) * (st.dayAmt * st.rainAmt * mix(1.0, 0.65, storm))
                       + vec3(0.014, 0.020, 0.032) * (st.nightAmt * NIGHT_BRIGHTNESS);
        vSkyLit = baseSky + rainSheen;
        vWeatherAlpha = 0.76 * (1.0 - smoothstep(18.0, 42.0, length(playerPos)) * 0.35);
    #endif

    gl_Position = gl_ProjectionMatrix * vPos;
}
