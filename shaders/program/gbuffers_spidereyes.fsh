// Helios GT - Spider/Enderman/Dragon Emissive Eyes Fragment Shader (hoisted sky & single inversesqrt!)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"

uniform sampler2D gtexture;
uniform float nightVision;
uniform float blindness;
uniform float darknessFactor;
uniform float far;
uniform int isEyeInWater;
uniform ivec2 eyeBrightnessSmooth;
uniform vec3 fogColor;
#ifdef DIM_NETHER
uniform vec3 cameraPosition;
#endif
#ifdef DIM_END
uniform float endFlashIntensity;
#endif

in vec2 texCoord;
in vec4 vertColor;
in vec3 playerPos;
#ifdef DIM_OVERWORLD
flat in vec3 vSunDir;
flat in vec3 vHorizonCol;
flat in vec4 vSkyParams;
#endif

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 tex = texture(gtexture, texCoord) * vertColor;
    if (tex.a < 0.01) discard;

    vec3 col       = toLinear(tex.rgb) * 2.5;
    float distSq   = dot(playerPos, playerPos);
    float invDist  = (distSq > 1e-8) ? inversesqrt(distSq) : 1.0;
    float dist     = distSq * invDist;
    vec3  worldDir = (distSq > 1e-8) ? (playerPos * invDist) : vec3(0.0, 0.0, -1.0);

    #ifdef DIM_OVERWORLD
        SkyTime st;
        st.sunDir    = vSunDir;
        st.moonDir   = -vSunDir;
        st.lightDir  = vSunDir;
        st.sunHeight = vSkyParams.x;
        st.dayAmt    = vSkyParams.y;
        st.nightAmt  = 1.0 - smoothstep(-0.18, 0.06, st.sunHeight);
        st.sunsetAmt = vSkyParams.z;
        st.rainAmt   = vSkyParams.w;

        float eyeSky = float(eyeBrightnessSmooth.y) / 240.0;
        col = applyOverworldFog(col, playerPos, dist, worldDir, st, vHorizonCol, far, isEyeInWater, eyeSky, nightVision, blindness, darknessFactor);
    #elif defined(DIM_NETHER)
        vec4 mist = netherMist(playerPos, cameraPosition.y, far, netherHaze(fogColor), isEyeInWater, max(blindness, darknessFactor));
        col = col * mist.a + mist.rgb;
    #else
        col = applyEndFog(col, dist, far, endFlashIntensity, blindness, darknessFactor);
    #endif

    fragColor = vec4(sanitizeHDR(col), tex.a);
}
