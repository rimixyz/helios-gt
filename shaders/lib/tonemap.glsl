// ============================================================================
// Helios GT - Natural GT / AgX Filmic / ACES Tonemapping
// & Color Grading (OpenGL 3.30)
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

    val = agxMat * max(val, vec3(1e-6));
    vec3 logColor = log2(val);
    if (punchy) {
        // Least-squares fit to the original contrast + Punchy power curve
        // over [-1, 1]. Max scalar error < 0.0006 before the color matrix.
        vec3 x = clamp(logColor * 0.12121212 + 0.51199152, -1.0, 1.0);
        vec3 p = (((((((-0.04759139 * x + 0.07400053) * x + 0.42642564) * x
                      + 0.00365366) * x - 0.90291623) * x - 0.39622596) * x
                      + 0.78868889) * x + 0.81808600) * x + 0.23431399;
        const mat3 satMat = mat3(
             1.15748, -0.04252, -0.04252,
            -0.14304,  1.05696, -0.14304,
            -0.01444, -0.01444,  1.18556);
        return saturate((agxMatInv * satMat) * p);
    }
    val = agxDefaultContrastApprox(saturate(logColor * 0.06060606 + 0.75599576));
    return saturate(agxMatInv * val);
}

vec3 tonemapACES(vec3 x) {
    const float a = 2.51;
    const float b = 0.03;
    const float c = 2.43;
    const float d = 0.59;
    const float e = 0.14;
    return saturate((x * (a * x + b)) / (x * (c * x + d) + e));
}

// A soft shoulder in display space. Mixing a little intensity into
// each channel before compression keeps dark colors from clipping.
// The curve starts at black, is monotone and needs no logarithms.
vec3 tonemapNaturalGT(vec3 hdr) {
    float neutral = dot(hdr, vec3(0.25, 0.60, 0.15));
    vec3 x = mix(hdr, vec3(neutral), 0.115);
    return saturate(x / (0.902 * x + 0.30 * sqrt(x) + 0.116));
}

vec3 tonemapToSRGB(vec3 hdr) {
    #if TONEMAP_MODE == 1
        return tonemapAgX(hdr, true);
    #elif TONEMAP_MODE == 2
        return tonemapAgX(hdr, false);
    #elif TONEMAP_MODE == 3
        return toSRGB(tonemapACES(hdr));
    #else
        return tonemapNaturalGT(hdr);
    #endif
}

// Final Vibrance, Saturation, Contrast & Anti-Banding Dithering
vec3 applyColorGrading(vec3 srgb, vec2 uv, vec2 fragCoordXY) {
    srgb = saturate((srgb - 0.5) * CONTRAST + 0.5);

    // Both values are compile-time constants. Skip neutral grading.
    if (VIBRANCE != 1.0 || SATURATION != 1.0) {
        float lum = luma(srgb);
        float maxC = max(max(srgb.r, srgb.g), srgb.b);
        float minC = min(min(srgb.r, srgb.g), srgb.b);
        float vibScale = 1.0 + (VIBRANCE - 1.0) * (1.0 - (maxC - minC));
        srgb = saturate(mix(vec3(lum), srgb, vibScale * SATURATION));
    }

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
