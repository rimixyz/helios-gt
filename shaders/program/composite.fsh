// Helios GT - Composite Quarter-Res Bloom Prefilter (colortex0 -> colortex5 @ 0.25x0.25, 236 KB!)
// 4x fewer pixels than 0.5x0.5; 4 bilinear taps at +-1 fullTexel cover exact 4x4 = 16 full-res pixels!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"

uniform sampler2D colortex0;

in vec2 texCoord;

/* RENDERTARGETS: 5 */
layout(location = 0) out vec4 outBloom;

vec3 extractBright(vec3 c) {
    c = sanitizeHDR(c);
    float peak = max(max(c.r, c.g), c.b);
    float contrib = max(peak - 1.25, 0.0) / max(peak, 1e-4);
    return min(c * contrib, vec3(12.0));
}

void main() {
    vec2 fullTexel = 1.0 / vec2(textureSize(colortex0, 0));
    vec3 b = vec3(0.0);
    b += extractBright(texture(colortex0, texCoord + vec2( fullTexel.x,  fullTexel.y)).rgb);
    b += extractBright(texture(colortex0, texCoord + vec2(-fullTexel.x,  fullTexel.y)).rgb);
    b += extractBright(texture(colortex0, texCoord + vec2( fullTexel.x, -fullTexel.y)).rgb);
    b += extractBright(texture(colortex0, texCoord + vec2(-fullTexel.x, -fullTexel.y)).rgb);
    outBloom = vec4(b * 0.25, 1.0);
}
