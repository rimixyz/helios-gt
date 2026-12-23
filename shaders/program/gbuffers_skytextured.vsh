// Helios GT - Sky Textured Vertex Shader

#include "/lib/settings.glsl"

out vec2 texCoord;
out vec3 viewPos;
out vec4 vertColor;

void main() {
    texCoord  = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vertColor = gl_Color;
    vec4 vPos = gl_ModelViewMatrix * gl_Vertex;
    viewPos   = vPos.xyz;
    gl_Position = gl_ProjectionMatrix * vPos;
}
