// Helios GT - Deferred1 Half-Res Copy Fragment Shader (Overworld SSR & Refraction -> colortex4)
// Uses colortex4 (gaux1) because Iris forbids reading colortex0..3 inside gbuffers_water!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"

uniform sampler2D colortex0;

in vec2 texCoord;

/* RENDERTARGETS: 4 */
layout(location = 0) out vec4 outHalfRes;

void main() {
    outHalfRes = vec4(texture(colortex0, texCoord).rgb, 1.0);
}
