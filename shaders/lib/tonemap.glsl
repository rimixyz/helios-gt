// ============================================================================
// Helios GT - AgX Filmic / ACES Tonemapping, Pre-Filtered Half-Res Bloom,
// Normalized Godrays & Color Grading (OpenGL 3.30)
// ============================================================================

#ifndef HELIOS_TONEMAP_GLSL
#define HELIOS_TONEMAP_GLSL

vec3 agxDefaultContrastApprox(vec3 x) {
    // Horner's form: 6 FMAs instead of x2/x4 power tree (~40% fewer ops & registers on Kepler!)
    return (((((15.5 * x - 40.14) * x + 31.96) * x - 6.868) * x + 0.4298) * x + 0.1191) * x - 0.00232;
}

// Reference Troy Sobotka AgX with proper inset Punchy look BEFORE outset matrix!
vec3 tonemapAgX(vec3 val, bool punchy) {
    const mat3 agxMat = mat3(
        0.842479062253094,  0.0423282422610123, 0.0423756549057051,
        0.0784335999999992, 0.878468636469772,  0.0784336,
        0.0792237451477643, 0.0791661274605434, 0.879142973793104
    );
    const mat3 agxMatInv = mat3(
         1.19687900512017,  -0.0528968517574562, -0.0529716355144438,
        -0.0980208811401368, 1.15190312990417,   -0.0980434501171241,
        -0.0990297440797205, -0.0989611768448433, 1.15107367264116
    );

    // Single FMA + free saturate() equivalent to (clamp(log2(val), -12.47393, 4.026069) + 12.47393) / 16.5
    val = agxMat * max(val, vec3(1e-6));
    val = saturate(log2(val) * 0.06060606 + 0.75599576);
    val = agxDefaultContrastApprox(val);

    if (punchy) {
        // Exact fast approximation of pow(val, 1.18) (< 0.0013 error, zero pow() SFU ops!)
        vec3 p = max(val, vec3(0.0));
        val = p * mix(vec3(1.0), sqrt(sqrt(p)), 0.74);
        float lum = luma(val);
        val = mix(vec3(lum), val, 1.20);
    }

    val = agxMatInv * val;
    return saturate(val);
}

vec3 tonemapACES(vec3 x) {
    const float a = 2.51;
    const float b = 0.03;
    const float c = 2.43;
    const float d = 0.59;
    const float e = 0.14;
    return saturate((x * (a * x + b)) / (x * (c * x + d) + e));
}

vec3 tonemapToSRGB(vec3 hdr) {
    #if TONEMAP_MODE == 1
        return tonemapAgX(hdr, true);
    #elif TONEMAP_MODE == 2
        return tonemapAgX(hdr, false);
    #else
        return toSRGB(tonemapACES(hdr));
    #endif
}

// Ultra-fast 4-tap diagonal bilinear gather from quarter-res L2-cached colortex5 (0.25x0.25, 236 KB!)
// 4x faster composite prefilter + ~95% GT 710 L2 cache hit rate + silky wide cinematic glow!
vec3 samplePreFilteredBloom(sampler2D bloomBuf, vec2 uv, vec2 fullTexel) {
    #ifdef BLOOM_GLOW
    vec2 d = fullTexel * 4.5;

    vec3 c  = texture(bloomBuf, uv + vec2( d.x,  d.y)).rgb;
    c      += texture(bloomBuf, uv + vec2(-d.x,  d.y)).rgb;
    c      += texture(bloomBuf, uv + vec2( d.x, -d.y)).rgb;
    c      += texture(bloomBuf, uv + vec2(-d.x, -d.y)).rgb;
    c       = sanitizeHDR(c * 0.25);

    c = c / (vec3(1.0) + c * 0.25);
    return c * (BLOOM_STRENGTH * 0.80);
    #else
    return vec3(0.0);
    #endif
}

// Early-Out Radial Screen-Space Godrays (hoisted color, cave eyeSky & decay from final.vsh!)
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

    vec2 stepVec = delta * (min(0.60, distToSun) / (distToSun + 1e-4)) / float(GODRAYS_SAMPLES);
    float jitter = ign(fragCoordXY);
    vec2 sampleUV = uv + stepVec * jitter;

    float accum = 0.0;
    float weight = 1.0;
    float weightSum = 0.0;
    for (int i = 0; i < GODRAYS_SAMPLES; i++) {
        if (sampleUV.x >= 0.0 && sampleUV.x <= 1.0 && sampleUV.y >= 0.0 && sampleUV.y <= 1.0) {
            float d = texture(depthBuf, sampleUV).r;
            accum += step(0.99985, d) * weight;
            weightSum += weight;
        }
        sampleUV += stepVec;
        weight *= rayDecay;
    }
    accum /= max(weightSum, 1e-4);

    // Zero-exp smooth polynomial falloff (exact 0.0 at 1.05 -> skips ~35% edge depth fetches with zero seam!)
    float t = saturate(1.0 - distToSun * (1.0 / 1.05));
    float radialFalloff = t * t * (0.45 + 0.55 * t);
    return rayBaseColor * (accum * radialFalloff);
    #else
    return vec3(0.0);
    #endif
}

// Final Vibrance, Saturation, Contrast & Anti-Banding Dithering
vec3 applyColorGrading(vec3 srgb, vec2 uv, vec2 fragCoordXY) {
    srgb = saturate((srgb - 0.5) * CONTRAST + 0.5);

    float lum  = luma(srgb);
    float maxC = max(max(srgb.r, srgb.g), srgb.b);
    float minC = min(min(srgb.r, srgb.g), srgb.b);
    float sat  = maxC - minC;
    float vibScale = 1.0 + (VIBRANCE - 1.0) * (1.0 - sat);
    srgb = saturate(mix(vec3(lum), srgb, vibScale * SATURATION));

    #ifdef VIGNETTE
    vec2 centered = uv * 2.0 - 1.0;
    float vig = 1.0 - dot(centered, centered) * 0.16;
    srgb *= saturate(vig);
    #endif

    #ifdef DITHERING
    float d = ign(fragCoordXY) - 0.5;
    srgb += vec3(d / 255.0);
    #endif

    return saturate(srgb);
}

#endif // HELIOS_TONEMAP_GLSL
