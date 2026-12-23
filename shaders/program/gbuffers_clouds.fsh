// Helios GT - Vanilla Clouds Fragment Shader (when CLOUD_STYLE == 0, vertex-hoisted colors!)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"

uniform sampler2D gtexture;
uniform float alphaTestRef;
uniform float far;
uniform int isEyeInWater;

in vec2 texCoord;
in vec4 vertColor;
in vec3 playerPos;
in vec3 worldNormal;
#ifdef DIM_OVERWORLD
flat in vec3 vLightDir;
flat in vec3 vCloudLit;
flat in vec3 vCloudDark;
#endif

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    if (isEyeInWater != 0) discard;
    vec4 tex = texture(gtexture, texCoord);
    float alpha = tex.a * vertColor.a;
    if (alpha < max(alphaTestRef, 0.01)) discard;

    #ifdef DIM_OVERWORLD
        vec3 wNorm = safeNormalize(worldNormal, vec3(0.0, 1.0, 0.0));
        float NdotL = saturate(dot(wNorm, vLightDir) * 0.5 + 0.5);
        vec3 col = toLinear(tex.rgb) * mix(vCloudDark, vCloudLit, NdotL);
        float distFade = 1.0 - smoothstep(far * 0.9, far * 2.4, length(playerPos.xz));
        fragColor = vec4(max(col, vec3(0.0)), alpha * 0.88 * distFade);
    #else
        fragColor = vec4(toLinear(tex.rgb * vertColor.rgb), alpha);
    #endif
}
