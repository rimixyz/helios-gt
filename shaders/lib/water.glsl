// ============================================================================
// Helios GT - Realistic Water: Multi-Wave Normals, Beer-Lambert Depth,
// Anchored Caustics, GGX Sun Sparkle & Long-Range Half-Res SSR.
// ============================================================================

#ifndef HELIOS_WATER_GLSL
#define HELIOS_WATER_GLSL

vec2 waterWaveGradient(vec2 worldXZ, float timeSec, float distSq) {
    vec2 g = vec2(0.0);

    float p1 = dot(worldXZ, vec2(1.15, 0.72)) + timeSec * 1.45;
    g += vec2(1.15, 0.72) * cos(p1) * 0.032;

    float p2 = dot(worldXZ, vec2(-0.88, 1.42)) - timeSec * 1.85;
    g += vec2(-0.88, 1.42) * cos(p2) * 0.026;

    // Distance LOD: skip high-frequency sub-pixel ripples past 36m (50% fewer cos() ops & cleaner horizon!)
    if (distSq < 1296.0) {
        float detailFade = 1.0 - smoothstep(576.0, 1296.0, distSq);
        float p3 = dot(worldXZ, vec2(2.65, -1.95)) + timeSec * 2.55;
        g += vec2(2.65, -1.95) * cos(p3) * (0.015 * detailFade);

        float p4 = dot(worldXZ, vec2(-3.40, -2.85)) - timeSec * 3.10;
        g += vec2(-3.40, -2.85) * cos(p4) * (0.009 * detailFade);
    }

    return g * WATER_WAVE_STRENGTH;
}

vec3 computeWaterNormalWorld(vec3 baseNormalWorld, vec3 worldPos, float distSq, float timeSec, float waveBoost) {
    #ifdef WATER_WAVES
    float horiz = saturate(abs(baseNormalWorld.y));
    // Early-out on vertical waterfalls (saves cos() ops & keeps smooth vertical flow)
    if (horiz < 0.01) return baseNormalWorld;
    vec2 grad = waterWaveGradient(worldPos.xz + vec2(worldPos.y * 0.35), timeSec, distSq) * (horiz * waveBoost);
    vec3 perturbed = normalize(vec3(-grad.x, baseNormalWorld.y >= 0.0 ? 1.0 : -1.0, -grad.y));
    #ifdef HELIOS_FAST_WATER
    if (horiz > 0.999) return perturbed;
    #endif
    return normalize(mix(baseNormalWorld, perturbed, horiz));
    #else
    return baseNormalWorld;
    #endif
}

// Lightweight procedural water caustics anchored to riverbed world coordinates (zero pow()!)
float computeWaterCaustics(vec2 floorWorldXZ, float timeSec) {
    vec2 uv1 = floorWorldXZ * 0.55 + vec2(timeSec * 0.16, -timeSec * 0.11);
    vec2 uv2 = floorWorldXZ * 0.78 + vec2(-timeSec * 0.13, timeSec * 0.19);
    float n1 = sin(uv1.x * 3.1 + sin(uv1.y * 2.7)) * 0.5 + 0.5;
    float n2 = sin(uv2.y * 3.4 + cos(uv2.x * 2.9)) * 0.5 + 0.5;
    float c = abs(n1 - n2);
    return pow3(saturate(1.0 - c * 1.65));
}

// GGX Microfacet Specular Highlight (crisp shimmering golden sun path on waves)
float ggxSunSpecular(vec3 N, vec3 V, vec3 L, float roughness) {
    vec3 H = safeNormalize(V + L, N);
    float NdotH = max(dot(N, H), 0.0);
    float NdotL = max(dot(N, L), 0.0);
    float NdotV = max(dot(N, V), 0.001);
    if (NdotL <= 0.0) return 0.0;

    float a  = roughness * roughness;
    float a2 = a * a;
    float denom = NdotH * NdotH * (a2 - 1.0) + 1.0;
    float k = sqr(roughness + 1.0) * 0.125;
    float gV = NdotV * (1.0 - k) + k;
    float gL = NdotL * (1.0 - k) + k;
    // Cancel the common cosines and evaluate the distribution and
    // visibility with one reciprocal. Taper at grazing incidence.
    float denomGGX = (PI * denom * denom + 1e-5) * (4.0 * gV * gL);
    return min((a2 * saturate(NdotL * 512.0)) / denomGGX, 18.0);
}

#ifdef WATER_SSR
// Long-range Screen-Space Reflections reading half-res colortex4 + depthtex1
// Near-plane guarded, view-space Z thickness checked in both march & binary refine!
vec4 traceWaterSSR(
    sampler2D colorBuf,
    sampler2D depthBuf,
    vec3 viewPos,
    vec3 normalView,
    mat4 proj,
    mat4 projInv,
    vec2 fragCoordXY,
    vec3 screenPos
) {
    float invDist = inversesqrt(max(dot(viewPos, viewPos), 1e-6));
    vec3 reflDir = reflect(viewPos * invDist, normalView);
    if (reflDir.z >= 0.08) return vec4(0.0);

    // For a perspective camera, clip.w = -view.z. Move along a projected
    // homogeneous ray, so only a divide is needed to recover each screen hit.
    vec4 origin = vec4(screenPos, 1.0) * (-viewPos.z);
    vec4 delta = proj * vec4(reflDir, 0.0);
    delta.xyz = (delta.xyz + delta.w) * 0.5;
    float stepLen = clamp(0.06 / invDist, 0.35, 2.8);
    float grow = (SSR_STEPS <= 4) ? 2.25 : (SSR_STEPS <= 6) ? 1.72 : (SSR_STEPS <= 8) ? 1.56 : 1.42;
    float t = stepLen * (0.35 + 0.65 * ign(fragCoordXY));
    float prev = 0.0;
    vec2 hitScreen = vec2(0.0);
    bool hit = false;
    float maxThick = 0.0;
    for (int i = 0; i < SSR_STEPS; i++) {
        vec4 ray = origin + delta * t;
        if (ray.w < 0.05) break;
        vec3 sp = ray.xyz / ray.w;
        if (any(lessThan(sp, vec3(0.0))) || any(greaterThan(sp, vec3(1.0)))) break;
        float sd = textureLod(depthBuf, sp.xy, 0.0).r;
        if (sd < min(0.9999, sp.z)) {
            float thickness = screenDepthToViewZ(sd, projInv) + ray.w;
            maxThick = max(stepLen * 2.2, 1.8);
            if (thickness > 0.0 && thickness < maxThick) {
                hitScreen = sp.xy;
                hit = true;
                break;
            }
        }
        prev = t;
        stepLen *= grow;
        t += stepLen;
    }
    if (!hit) return vec4(0.0);

    // The valid endpoints are on the same side of the near plane.
    const int refinements = (SSR_STEPS <= 6) ? 1 : 2;
    for (int j = 0; j < refinements; j++) {
        float mid = (prev + t) * 0.5;
        vec4 ray = origin + delta * mid;
        vec3 sp = ray.xyz / ray.w;
        float sd = textureLod(depthBuf, sp.xy, 0.0).r;
        if (sd < min(0.9999, sp.z) && screenDepthToViewZ(sd, projInv) + ray.w < maxThick) {
            t = mid;
            hitScreen = sp.xy;
        } else {
            prev = mid;
        }
    }

    // hitScreen was already depth-tested on every path that assigns it.
    vec2 edge = smoothstep(0.0, 0.11, min(hitScreen, 1.0 - hitScreen));
    float fade = edge.x * edge.y * (1.0 - smoothstep(-0.15, 0.08, reflDir.z));

    vec3 reflColor = sanitizeHDR(textureLod(colorBuf, hitScreen, 0.0).rgb);
    return vec4(reflColor, fade);
}
#endif

#endif // HELIOS_WATER_GLSL
