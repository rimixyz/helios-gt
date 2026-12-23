// Helios GT - Shadow Cutout Fragment Shader (Depth-only, ZERO shadowcolor0 allocation!)

#include "/lib/settings.glsl"

uniform sampler2D gtexture;
uniform float alphaTestRef;

in vec2 texCoord;
flat in int vSolidShadow;

void main() {
    // Skip gtexture fetch completely on solid leaf shadows (huge jungle shadow speedup!)
    // Do NOT multiply by gl_Color.a (separateAo=true stores vanilla AO there!)
    if (vSolidShadow == 0 && texture(gtexture, texCoord).a < max(alphaTestRef, 0.1)) discard;
}
