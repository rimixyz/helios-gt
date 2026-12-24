// Helios GT - Sky Basic Vertex Shader

#include "/lib/settings.glsl"

out vec3 viewPos;

void main() {
    // The pack draws its own sky. Clip this mesh before rasterization.
    viewPos = vec3(0.0);
    gl_Position = vec4(0.0, 0.0, 2.0, 1.0);
}
