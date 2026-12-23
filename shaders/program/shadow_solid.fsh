// Helios GT - Shadow Solid Fragment Shader (Empty Z-only fast path for GT 710!)

#include "/lib/settings.glsl"

void main() {
    // Hardware Z-only write: zero texture fetch, zero discard, zero shadowcolor0 write!
}
