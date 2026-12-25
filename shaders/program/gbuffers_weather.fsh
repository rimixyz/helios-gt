// Helios GT - Rain & Snow Weather Fragment Shader (vertex-hoisted sky!)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"

uniform sampler2D gtexture;
uniform float alphaTestRef;
uniform float frameTimeCounter;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;

#include "/lib/lighting.glsl"

in vec2 texCoord;
in vec2 lmCoord;
in vec4 vertColor;
in vec3 playerPos;
#ifdef DIM_OVERWORLD
flat in vec3 vSkyLit;
in float vWeatherAlpha;
#endif

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 tex = texture(gtexture, texCoord) * vertColor;
    if (tex.a < max(alphaTestRef, 0.01)) discard;

    vec3 albedo = toLinear(tex.rgb);

    #ifdef DIM_OVERWORLD
        vec3 artLit = computeArtificialLight(lmCoord.x, playerPos, vec3(0.0, 1.0, 0.0), heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
        vec3 col = albedo * (vSkyLit * (0.25 + 0.75 * lmCoord.y) + artLit * 1.55);
        fragColor = vec4(sanitizeHDR(col), tex.a * vWeatherAlpha);
    #else
        fragColor = vec4(sanitizeHDR(albedo), tex.a * 0.68);
    #endif
}
