// Helios GT - Sky Basic Fragment Shader
// The full-screen sky is rendered in prepare or deferred.

#include "/lib/settings.glsl"

in vec3 viewPos;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    discard;
    fragColor = vec4(0.0);
}
