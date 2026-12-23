// Helios GT - Deferred1 Half-Res Copy Vertex Shader (colortex0 -> colortex1 @ 0.5x0.5)

#include "/lib/settings.glsl"

out vec2 texCoord;

void main() {
    texCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    gl_Position = gl_ProjectionMatrix * (gl_ModelViewMatrix * gl_Vertex);
}
