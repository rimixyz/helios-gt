// Helios GT - Beacon Beam Vertex Shader

#include "/lib/settings.glsl"

out vec2 texCoord;
out vec4 vertColor;

void main() {
    texCoord  = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vertColor = gl_Color;
    gl_Position = gl_ProjectionMatrix * (gl_ModelViewMatrix * gl_Vertex);
}
