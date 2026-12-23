// Helios GT - Sky Basic Fragment Shader
// Discards vanilla sky geometry; complete gapless sky + clouds render in deferred.fsh
// AFTER opaque terrain (zero horizon gap & zero wasted sky/cloud overdraw behind hills/caves!).

#include "/lib/settings.glsl"

in vec3 viewPos;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    discard;
    fragColor = vec4(0.0);
}
