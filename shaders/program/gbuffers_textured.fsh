// Helios GT - Particles & Textured Geometry Fragment Shader (vertex-hoisted sky!)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"

uniform sampler2D gtexture;
uniform float alphaTestRef;
uniform float nightVision;
uniform float blindness;
uniform float darknessFactor;
uniform float frameTimeCounter;
uniform float far;
uniform int isEyeInWater;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
uniform ivec2 eyeBrightnessSmooth;
uniform vec3 fogColor;
#ifdef DIM_NETHER
uniform vec3 cameraPosition;
#endif
#ifdef DIM_END
uniform float endFlashIntensity;
#endif

#include "/lib/lighting.glsl"

in vec2 texCoord;
in vec2 lmCoord;
in vec4 vertColor;
in vec3 playerPos;

#ifdef DIM_OVERWORLD
flat in vec3 vSunDir;
flat in vec3 vDirectCol;
flat in vec3 vZenithCol;
flat in vec3 vHorizonCol;
flat in vec4 vSkyParams;
#endif

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 tex = texture(gtexture, texCoord) * vertColor;
    if (tex.a < max(alphaTestRef, 0.004)) discard;

    vec3 albedo    = toLinear(tex.rgb);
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

        #ifdef TEXTURED_LIT
            vec3 skyAmb = mix(vZenithCol, vHorizonCol, 0.55) * 0.45 * (0.15 + 0.85 * lmCoord.y * lmCoord.y);
            vec3 sunLit = vDirectCol * 0.65 * smoothstep(0.4, 0.95, lmCoord.y);
            vec3 artLit = computeArtificialLight(lmCoord.x, playerPos, vec3(0.0, 1.0, 0.0), heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
            vec3 floorL = vec3(0.014) * (CAVE_BRIGHTNESS / 0.08) + vec3(0.45) * nightVision;
            vec3 col = albedo * (skyAmb + sunLit + artLit + floorL);
            if (lmCoord.x > 0.92 && luma(albedo) > 0.45) {
                col = max(col, albedo * 1.9);
            }
        #else
            float dayScale = mix(1.35, 0.78 * mix(1.0, 0.60, saturate(thunderStrength)), st.rainAmt);
            vec3 col = albedo * mix(0.28 * NIGHT_BRIGHTNESS, dayScale, st.dayAmt);
        #endif
        float eyeSky = float(eyeBrightnessSmooth.y) / 240.0;
        col = applyOverworldFog(col, playerPos, dist, worldDir, st, vHorizonCol, far, isEyeInWater, eyeSky, nightVision, blindness, darknessFactor);
        fragColor = vec4(sanitizeHDR(col), tex.a);
    #elif defined(DIM_NETHER)
        vec3 haze = netherHaze(fogColor);
        vec3 col = albedo * (0.55 + computeArtificialLight(lmCoord.x, playerPos, vec3(0.0, 1.0, 0.0), heldBlockLightValue, heldBlockLightValue2, frameTimeCounter));
        vec4 mist = netherMist(playerPos, cameraPosition.y, far, haze, isEyeInWater, max(blindness, darknessFactor));
        col = col * mist.a + mist.rgb;
        fragColor = vec4(sanitizeHDR(col), tex.a);
    #else
        vec3 col = albedo * (0.65 + computeArtificialLight(lmCoord.x, playerPos, vec3(0.0, 1.0, 0.0), heldBlockLightValue, heldBlockLightValue2, frameTimeCounter));
        col = applyEndFog(col, dist, far, endFlashIntensity, blindness, darknessFactor);
        fragColor = vec4(sanitizeHDR(col), tex.a);
    #endif
}
