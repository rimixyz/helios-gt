// Helios GT - Blur bloom and integrate sun shafts at 1/4 width and height.
// Iris flips colortex5 between composite and composite1. Only sample the first
// side if the bright pass ran. The final pass upsamples both effects together.
#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/space.glsl"

#ifdef BLOOM_GLOW
uniform sampler2D colortex5;
#endif
#if defined(DIM_OVERWORLD) && defined(GODRAYS)
uniform sampler2D depthtex0;
uniform mat4 gbufferProjectionInverse;
#endif

uniform float viewWidth;
uniform float viewHeight;
uniform float aspectRatio;
uniform int isEyeInWater;

in vec2 texCoord;
flat in vec2 vSunScreenUV;
flat in vec3 vRayBaseColor;
flat in float vRayDecay;

/* RENDERTARGETS: 5 */
layout(location = 0) out vec4 outLight;

// Soft center-weighted kernel on the quarter-size bright pass.
vec3 samplePreFilteredBloom(sampler2D bloomBuf, vec2 uv, vec2 fullTexel) {
    #ifdef BLOOM_GLOW
    vec2 d = fullTexel * 5.0;

    vec3 c  = texture(bloomBuf, uv + vec2( d.x,  d.y)).rgb;
    c      += texture(bloomBuf, uv + vec2(-d.x,  d.y)).rgb;
    c      += texture(bloomBuf, uv + vec2( d.x, -d.y)).rgb;
    c      += texture(bloomBuf, uv + vec2(-d.x, -d.y)).rgb;
    c       = c * 0.20 + texture(bloomBuf, uv).rgb * 0.20;

    c = c / (vec3(1.0) + c * 0.25);
    return c * (BLOOM_STRENGTH * 0.80);
    #else
    return vec3(0.0);
    #endif
}

// Early-Out Radial Screen-Space Godrays (hoisted color, cave eyeSky & decay from composite1.vsh!)
vec3 computeScreenGodrays(
    sampler2D depthBuf,
    vec2 uv,
    vec2 sunScreenUV,
    vec3 rayBaseColor,
    float rayDecay,
    float aspect,
    vec2 fragCoordXY
) {
    #ifdef GODRAYS
    if (max(rayBaseColor.r, max(rayBaseColor.g, rayBaseColor.b)) <= 0.001) return vec3(0.0);

    vec2 delta = sunScreenUV - uv;
    float distToSun = length(vec2(delta.x * aspect, delta.y));
    if (distToSun >= 1.05) return vec3(0.0);

    // A nearby wall (or hand) has almost no air in front of it.
    // Use view depth so a bright opening cannot paint a ray over it.
    #ifdef DIM_OVERWORLD
    float front = textureLod(depthBuf, uv, 0.0).r;
    float pathFade = smoothstep(1.5, 10.0, -screenDepthToViewZ(front, gbufferProjectionInverse));
    if (pathFade <= 0.001) return vec3(0.0);
    rayBaseColor *= pathFade;
    #endif

    vec2 stepVec = delta * (min(0.60, distToSun) / (distToSun + 1e-4)) / float(GODRAYS_SAMPLES);
    float jitter = ign(fragCoordXY);
    vec2 sampleUV = uv + stepVec * jitter;

    float accum = 0.0;
    float weight = 1.0;
    float weightSum = 0.0;
    for (int i = 0; i < GODRAYS_SAMPLES; i++) {
        if (sampleUV.x >= 0.0 && sampleUV.x <= 1.0 && sampleUV.y >= 0.0 && sampleUV.y <= 1.0) {
            float d = textureLod(depthBuf, sampleUV, 0.0).r;
            accum += step(0.99999, d) * weight;
            weightSum += weight;
        }
        sampleUV += stepVec;
        weight *= rayDecay;
    }
    accum /= max(weightSum, 1e-4);

    // Fade to zero before leaving the radial sampling region.
    float t = saturate(1.0 - distToSun * (1.0 / 1.05));
    float radialFalloff = t * t * (0.45 + 0.55 * t);
    return rayBaseColor * (accum * radialFalloff);
    #else
    return vec3(0.0);
    #endif
}

void main() {
    vec3 light = vec3(0.0);
    #ifdef BLOOM_GLOW
        light = samplePreFilteredBloom(colortex5, texCoord, 1.0 / vec2(viewWidth, viewHeight));
    #endif
    #if defined(DIM_OVERWORLD) && defined(GODRAYS)
        if (isEyeInWater == 0) {
            light += computeScreenGodrays(depthtex0, texCoord, vSunScreenUV,
                vRayBaseColor, vRayDecay, aspectRatio, gl_FragCoord.xy);
        }
    #endif
    outLight = vec4(light, 1.0);
}
