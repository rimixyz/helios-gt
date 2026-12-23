// Helios GT - Final Post-Processing Fragment Shader
// Compact R11F_G11F_B10F HDR buffers (~10.5 MB total VRAM on GT 710; L2-cached 0.25x bloom!)

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/tonemap.glsl"

/*
const int colortex0Format = R11F_G11F_B10F;
const int colortex4Format = R11F_G11F_B10F;
const int colortex5Format = R11F_G11F_B10F;
*/
const bool colortex0Clear = true;
const bool colortex4Clear = false;
const bool colortex5Clear = false;
const vec4 colortex0ClearColor = vec4(0.0, 0.0, 0.0, 1.0);

uniform sampler2D colortex0;
#ifdef BLOOM_GLOW
uniform sampler2D colortex5;
#endif
#if defined(DIM_OVERWORLD) && defined(GODRAYS)
uniform sampler2D depthtex0;
#endif

uniform float viewWidth;
uniform float viewHeight;
uniform float aspectRatio;
uniform int isEyeInWater;

in vec2 texCoord;
flat in vec2 vSunScreenUV;
flat in vec3 vRayBaseColor;
flat in float vRayDecay;

layout(location = 0) out vec4 fragColor;

void main() {
    vec3 hdr = sanitizeHDR(texture(colortex0, texCoord).rgb);

    // Smooth pre-filtered quarter-res L2-cached HDR bloom glow (sun, water sparkle, torches, beacons, lava)
    #ifdef BLOOM_GLOW
    hdr += samplePreFilteredBloom(colortex5, texCoord, vec2(1.0 / viewWidth, 1.0 / viewHeight));
    #endif

    #ifdef DIM_OVERWORLD
        if (isEyeInWater == 0) {
            #ifdef GODRAYS
            hdr += computeScreenGodrays(
                depthtex0, texCoord, vSunScreenUV, vRayBaseColor,
                vRayDecay, aspectRatio, gl_FragCoord.xy
            );
            #endif
        } else if (isEyeInWater == 1) {
            hdr *= vec3(0.76, 0.96, 1.08);
        }
    #endif

    // Exposure -> Reference AgX Punchy / Natural / ACES -> Color Grading + Anti-Banding Dither
    vec3 srgb = tonemapToSRGB(hdr * EXPOSURE);
    srgb = applyColorGrading(srgb, texCoord, gl_FragCoord.xy);

    fragColor = vec4(srgb, 1.0);
}
