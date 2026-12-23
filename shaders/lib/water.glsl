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

vec3 computeWaterNormalWorld(vec3 baseNormalWorld, vec3 worldPos, float distSq, float timeSec) {
    #ifdef WATER_WAVES
    float horiz = saturate(abs(baseNormalWorld.y));
    // Early-out on vertical waterfalls (saves cos() ops & keeps smooth vertical flow)
    if (horiz < 0.01) return baseNormalWorld;
    vec2 grad = waterWaveGradient(worldPos.xz + vec2(worldPos.y * 0.35), timeSec, distSq) * horiz;
    vec3 perturbed = normalize(vec3(-grad.x, baseNormalWorld.y >= 0.0 ? 1.0 : -1.0, -grad.y));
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
    float D = a2 / (PI * denom * denom + 1e-5);

    float k = (roughness + 1.0);
    k = (k * k) * 0.125;
    float Gv = NdotV / (NdotV * (1.0 - k) + k);
    float Gl = NdotL / (NdotL * (1.0 - k) + k);

    return min((D * Gv * Gl) / (4.0 * NdotV * NdotL + 1e-4), 18.0);
}

#ifdef WATER_SSR
// Long-range Screen-Space Reflections reading half-res colortex1 + depthtex1
// Near-plane guarded, view-space Z thickness checked in both march & binary refine!
vec4 traceWaterSSR(
    sampler2D colorBuf,
    sampler2D depthBuf,
    vec3 viewPos,
    vec3 normalView,
    mat4 proj,
    mat4 projInv,
    vec2 fragCoordXY
) {
    vec3 viewDir = safeNormalize(viewPos, vec3(0.0, 0.0, -1.0));
    vec3 reflDir = reflect(viewDir, normalView);

    if (reflDir.z > 0.08) return vec4(0.0);

    float startDist = length(viewPos);
    float stepLen = clamp(startDist * 0.06, 0.35, 2.8);
    float grow    = (SSR_STEPS <= 6) ? 1.72 : (SSR_STEPS <= 8) ? 1.56 : 1.42;
    float jitter  = ign(fragCoordXY);

    vec3 rayPos  = viewPos + reflDir * (stepLen * (0.35 + 0.65 * jitter));
    vec3 prevPos = viewPos;
    bool hit = false;
    vec3 hitScreen = vec3(0.0);
    float hitMaxThick = 2.0;

    for (int i = 0; i < SSR_STEPS; i++) {
        // Near-plane guard prevents clip.w sign flip glitches
        if (rayPos.z >= -0.05) break;

        vec3 sp = viewToScreen(rayPos, proj);
        if (sp.x < 0.0 || sp.x > 1.0 || sp.y < 0.0 || sp.y > 1.0 || sp.z < 0.0 || sp.z > 1.0) {
            break;
        }

        float sceneDepth = texture(depthBuf, sp.xy).r;
        if (sceneDepth < 0.9999 && sp.z > sceneDepth) {
            float sceneViewZ = screenDepthToViewZ(sceneDepth, projInv);
            float thickness = sceneViewZ - rayPos.z;
            float maxThick = max(stepLen * 2.2, 1.8);
            if (thickness > 0.0 && thickness < maxThick) {
                hit = true;
                hitScreen = sp;
                hitMaxThick = maxThick;
                break;
            }
        }

        prevPos = rayPos;
        stepLen *= grow;
        rayPos += reflDir * stepLen;
    }

    if (!hit) return vec4(0.0);

    // 2 binary refinement steps with thickness guard (faster on GT 710, crisp with half-res colortex4!)
    vec3 a = prevPos;
    vec3 b = rayPos;
    for (int j = 0; j < 2; j++) {
        vec3 mid = (a + b) * 0.5;
        if (mid.z >= -0.05) { a = mid; continue; }
        vec3 sp = viewToScreen(mid, proj);
        float sd = texture(depthBuf, sp.xy).r;
        if (sd < 0.9999 && sp.z > sd) {
            float svz = screenDepthToViewZ(sd, projInv);
            float th = svz - mid.z;
            if (th > 0.0 && th < hitMaxThick) {
                b = mid;
                hitScreen = sp;
            } else {
                a = mid;
            }
        } else {
            a = mid;
        }
    }

    if (texture(depthBuf, hitScreen.xy).r >= 0.9999) return vec4(0.0);

    vec2 edge = smoothstep(0.0, 0.11, hitScreen.xy) * smoothstep(1.0, 0.89, hitScreen.xy);
    float fade = saturate(edge.x * edge.y) * smoothstep(0.08, -0.15, reflDir.z);

    vec3 reflColor = sanitizeHDR(texture(colorBuf, hitScreen.xy).rgb);
    return vec4(reflColor, fade);
}
#endif

#endif // HELIOS_WATER_GLSL
