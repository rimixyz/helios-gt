// Helios GT - Basic Colored Geometry Vertex Shader (leads, debug/hitboxes, fallback)

#include "/lib/settings.glsl"

out vec4 vertColor;

void main() {
    vertColor = gl_Color;
    gl_Position = gl_ProjectionMatrix * (gl_ModelViewMatrix * gl_Vertex);
}
