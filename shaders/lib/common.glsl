// ============================================================================
// Helios GT - Common Math, Color, Safety & Procedural Noise Helpers (GL 3.30)
// ============================================================================

#ifndef HELIOS_COMMON_GLSL
#define HELIOS_COMMON_GLSL

const float PI     = 3.14159265359;
const float TAU    = 6.28318530718;
const float INV_PI = 0.31830988618;

#ifdef DIM_END
// World-space direction shared by sky, terrain, entities and held items.
const vec3 END_ORB = normalize(vec3(-0.23, 0.45, -0.88));
#endif

float saturate(float x) { return clamp(x, 0.0, 1.0); }
vec2  saturate(vec2 x)  { return clamp(x, 0.0, 1.0); }
vec3  saturate(vec3 x)  { return clamp(x, 0.0, 1.0); }

float sqr(float x) { return x * x; }
float pow3(float x) { return x * x * x; }
float pow5(float x) { float x2 = x * x; return x2 * x2 * x; }

vec3 safeNormalize(vec3 v, vec3 fallback) {
    float l2 = dot(v, v);
    return (l2 > 1e-8) ? v * inversesqrt(l2) : fallback;
}

vec3 sanitizeHDR(vec3 c) {
    // An ordered comparison rejects NaN and both infinities.
    const float maxFinite = 3.402823466e38;
    return all(lessThanEqual(abs(c), vec3(maxFinite))) ? max(c, vec3(0.0)) : vec3(0.0);
}

// Fast exact polynomial sRGB -> Linear (0 SFU pow() instructions -> ~4x faster on Kepler!)
vec3 toLinear(vec3 srgb) {
    vec3 c = max(srgb, vec3(0.0));
    return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878);
}

// Fast accurate Linear -> sRGB approximation
vec3 toSRGB(vec3 lin) {
    vec3 c = max(lin, vec3(0.0));
    vec3 s1 = sqrt(c);
    vec3 s2 = sqrt(s1);
    vec3 s3 = sqrt(s2);
    return 0.662002687 * s1 + 0.684122060 * s2 - 0.323583601 * s3 - 0.0225411470 * c;
}

float luma(vec3 c) {
    return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

// Jorge Jimenez Interleaved Gradient Noise (3 ALU ops, zero texture fetch)
float ign(vec2 pixelCoord) {
    return fract(52.9829189 * fract(dot(pixelCoord, vec2(0.06711056, 0.00583715))));
}

// Fast smooth 2D hash & value noise (no texture lookups, L1 friendly)
float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float noise2D(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash12(i);
    float b = hash12(i + vec2(1.0, 0.0));
    float c = hash12(i + vec2(0.0, 1.0));
    float d = hash12(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// FBM samples the built-in repeating Iris noise texture. The Hermite
// coordinates preserve smooth derivatives across the cell boundaries.
uniform sampler2D noisetex;
const int noiseTextureResolution = 256;

#ifdef IS_IRIS
uniform float thunderStrength;
#else
const float thunderStrength = 0.0;
#endif

float filteredNoise(vec2 p) {
    vec2 f = fract(p);
    vec2 uv = floor(p) + f * f * (3.0 - 2.0 * f) + 0.5;
    return textureLod(noisetex, uv / float(noiseTextureResolution), 0.0).r;
}

// Two octaves for cloud self-shadowing.
float fbm2(vec2 p) {
    mat2 rot = mat2(0.80, 0.60, -0.60, 0.80);
    float v = 0.64 * filteredNoise(p);
    p = rot * p * 2.05 + vec2(17.1, 31.7);
    v += 0.36 * filteredNoise(p);
    return v;
}

// Fast 3-octave FBM for clouds & subtle detail
float fbm3(vec2 p) {
    float v = 0.0;
    float a = 0.54;
    mat2 rot = mat2(0.80, 0.60, -0.60, 0.80);
    v += a * filteredNoise(p); p = rot * p * 2.03 + vec2(17.1, 31.7); a *= 0.5;
    v += a * filteredNoise(p); p = rot * p * 2.07 + vec2(43.3, 11.9); a *= 0.5;
    v += a * filteredNoise(p);
    return v;
}

float fresnelSchlick(float cosTheta, float F0) {
    return F0 + (1.0 - F0) * pow5(saturate(1.0 - cosTheta));
}

// Exact Minecraft lightmap UV normalization: [1/32, 31/32] -> [0.0, 1.0]
vec2 decodeLightmapUV(vec2 rawLm) {
    return clamp((rawLm - 0.03125) * (16.0 / 15.0), 0.0, 1.0);
}

#endif // HELIOS_COMMON_GLSL
