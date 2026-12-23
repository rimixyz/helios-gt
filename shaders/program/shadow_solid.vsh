// Helios GT - Shadow Solid Vertex Shader (Z-only NVIDIA fast path, zero texture fetch!)

#include "/lib/settings.glsl"
#include "/lib/space.glsl"

void main() {
    vec4 clipPos = gl_ProjectionMatrix * (gl_ModelViewMatrix * gl_Vertex);
    clipPos.xyz /= clipPos.w;
    clipPos.xyz = distortShadowClip(clipPos.xyz);
    clipPos.w = 1.0;
    gl_Position = clipPos;
}
