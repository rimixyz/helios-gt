// Helios GT - Final Post-Processing Fragment Shader
// Keep the full-resolution path to one scene fetch and one filtered light fetch.

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/tonemap.glsl"

/*
const int colortex0Format = R11F_G11F_B10F;
const int colortex4Format = R11F_G11F_B10F;
const int colortex5Format = R11F_G11F_B10F;
*/
#if defined(DIM_OVERWORLD) && defined(FAST_SKY)
// prepare covers every pixel before the first blended draw.
const bool colortex0Clear = false;
#else
const bool colortex0Clear = true;
#endif
const bool colortex4Clear = false;
const bool colortex5Clear = false;
const vec4 colortex0ClearColor = vec4(0.0, 0.0, 0.0, 1.0);

uniform sampler2D colortex0;
#if defined(BLOOM_GLOW) || (defined(DIM_OVERWORLD) && defined(GODRAYS))
uniform sampler2D colortex5;
#endif
uniform int isEyeInWater;

in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

void main() {
    // R11F_G11F_B10F is unsigned. The sum of any three finite
    // channels is below this bound. A single ordered comparison also
    // rejects both NaN and infinity before the tone curve.
    vec3 hdr = texelFetch(colortex0, ivec2(gl_FragCoord.xy), 0).rgb;
    if (!(hdr.r + hdr.g + hdr.b < 200000.0)) hdr = vec3(0.0);
    #if defined(BLOOM_GLOW) || (defined(DIM_OVERWORLD) && defined(GODRAYS))
        hdr += texture(colortex5, texCoord).rgb;
    #endif
    #ifdef DIM_OVERWORLD
        if (isEyeInWater == 1) hdr *= vec3(0.76, 0.96, 1.08);
    #endif

    // White balance in linear light. Neutral compiles out completely.
    #if COLOR_TEMPERATURE != 2
        const float warmth = float(COLOR_TEMPERATURE - 2);
        hdr *= vec3(1.0) + vec3(0.065, -0.007, -0.120) * warmth;
    #endif

    // Exposure -> Natural GT / AgX / ACES -> Color Grading + Anti-Banding Dither
    vec3 srgb = tonemapToSRGB(hdr * EXPOSURE);
    srgb = applyColorGrading(srgb, texCoord, gl_FragCoord.xy);

    fragColor = vec4(srgb, 1.0);
}
