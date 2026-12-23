// Helios GT - Armor & Enchantment Glint Fragment Shader

#include "/lib/settings.glsl"
#include "/lib/common.glsl"

uniform sampler2D gtexture;

in vec2 texCoord;
in vec4 vertColor;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 tex = texture(gtexture, texCoord) * vertColor;
    if (tex.a < 0.004) discard;
    fragColor = vec4(toLinear(tex.rgb) * 1.45, tex.a);
}
