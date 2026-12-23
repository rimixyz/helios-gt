// Helios GT - Sky Basic Vertex Shader

#include "/lib/settings.glsl"

out vec3 viewPos;

void main() {
    vec4 vPos = gl_ModelViewMatrix * gl_Vertex;
    viewPos = vPos.xyz;
    gl_Position = gl_ProjectionMatrix * vPos;
}
