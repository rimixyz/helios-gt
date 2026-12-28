// Helios GT - First-Person Hand & Held Items Fragment Shader (vertex-hoisted sky & shadow!)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"

uniform sampler2D gtexture;
uniform float alphaTestRef;
#ifdef IS_IRIS
uniform int currentRenderedItemId;
#endif
uniform float nightVision;
uniform float frameTimeCounter;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
uniform vec3 fogColor;
#ifdef DIM_END
uniform float endFlashIntensity;
#endif

#include "/lib/lighting.glsl"

in vec2 texCoord;
in vec2 lmCoord;
in vec4 vertColor;
in vec3 worldNormal;

#ifdef DIM_OVERWORLD
flat in vec3 vLightDir;
flat in vec3 vDirectCol;
flat in vec3 vZenithCol;
flat in vec3 vHorizonCol;
flat in vec2 vDayRain;
flat in float vHandShadow;
#endif

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 tex = texture(gtexture, texCoord) * vertColor;
    if (tex.a < alphaTestRef) discard;

    vec3 albedoLinear = toLinear(tex.rgb);
    vec3 wNorm = safeNormalize(worldNormal, vec3(0.0, 1.0, 0.0));

    int item = 0;
    #ifdef IS_IRIS
    if (isLamp(currentRenderedItemId)) item = currentRenderedItemId;
    #endif
    #ifdef DIM_OVERWORLD
        vec3 lit = shadeOverworldSurface(
            albedoLinear, wNorm, vec3(0.0), vec3(0.0, 0.0, -1.0), lmCoord, 1.0,
            vHandShadow, item, vLightDir, vDirectCol,
            vZenithCol, vHorizonCol, vDayRain.x, vDayRain.y,
            heldBlockLightValue, heldBlockLightValue2,
            0.0, nightVision, frameTimeCounter
        );
        // Keep held items legible against the opening, even in the player's shadow.
        vec3 fill = vec3(0.032, 0.035, 0.042) * (CAVE_BRIGHTNESS / 0.12);
        fragColor = vec4(sanitizeHDR(max(lit, albedoLinear * fill)), tex.a);
    #elif defined(DIM_NETHER)
        vec3 lit = shadeNetherSurface(albedoLinear, wNorm, vec3(0.0), lmCoord, 1.0, item, netherHaze(fogColor), heldBlockLightValue, heldBlockLightValue2, nightVision, frameTimeCounter);
        fragColor = vec4(sanitizeHDR(lit), tex.a);
    #else
        vec3 lit = shadeEndSurface(albedoLinear, wNorm, vec3(0.0), lmCoord, 1.0, item, heldBlockLightValue, heldBlockLightValue2, nightVision, endFlashIntensity, frameTimeCounter);
        fragColor = vec4(sanitizeHDR(lit), tex.a);
    #endif
}
