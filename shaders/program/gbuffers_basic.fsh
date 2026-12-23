// Helios GT - Basic Colored Geometry Fragment Shader

#include "/lib/settings.glsl"
#include "/lib/common.glsl"

in vec4 vertColor;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    if (vertColor.a < 0.004) discard;
    fragColor = vec4(toLinear(vertColor.rgb), vertColor.a);
}
