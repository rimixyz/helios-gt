// ============================================================================
// Helios GT - Physical Direct/Hemisphere Lighting, Shadows, SSS & Emissives
// Uses shadowtex0 (shadowTranslucent=false -> zero shadow copy & crisp riverbeds).
// ============================================================================

#ifndef HELIOS_LIGHTING_GLSL
#define HELIOS_LIGHTING_GLSL

#if defined(DIM_OVERWORLD) && defined(ENABLE_SHADOWS) && defined(HELIOS_USE_SHADOW_SAMPLER)
#include "/lib/space.glsl"
// Skylight travels with the chunk. Even before the shadow map reaches
// a roof or canopy, keep its indirect shade. Open sky stays fully lit.
float distantSunVisibility(float skyLight) {
    #ifdef HELIOS_VERTEX_LIGHT
    float openSky = saturate((skyLight - 0.60) * 2.50);
    return openSky * openSky;
    #else
    return smoothstep(0.60, 0.94, skyLight);
    #endif
}

// Water and moving models do not share the terrain caster triangles.
// Keep their projection independent of the terrain vertex lookup.
vec3 projectCaster(vec3 playerPos, float distFromPlayer, vec3 worldNormal,
                   vec3 lightDirWorld, float NdotL, bool allowBackface) {
    vec3 samplePlayerPos = playerPos;
    #ifdef PIXELATED_SHADOWS
    vec3 worldPos = playerPos + cameraPosition + worldNormal * 0.01;
    worldPos = (floor(worldPos * 16.0) + 0.5) / 16.0;
    samplePlayerPos = worldPos - cameraPosition;
    #endif

    // Offset backlit foliage toward the light to avoid self-occlusion.
    float clampedNdotL = max(NdotL, 0.0);
    // Smaller texels close to the player need less offset at the feet.
    float slopeBias = mix(0.145, 0.028, clampedNdotL) * mix(0.62, 1.0, smoothstep(1.0, 8.0, distFromPlayer));
    float resScale  = (shadowDistance * shadowFocus / 48.0) * (1024.0 / float(shadowMapResolution));
    vec3 biasDir    = (allowBackface && NdotL < 0.0) ? lightDirWorld : worldNormal;
    vec3 biasedPos  = samplePlayerPos + biasDir * (slopeBias * resScale * (0.45 + distFromPlayer * 0.012));

    // Fast orthographic shadow projection (saves full mat4*vec4 + 3-component /w division per pixel!)
    vec3 shadowView = mat3(shadowModelView) * biasedPos + shadowModelView[3].xyz;
    return vec3(shadowProjection[0][0], shadowProjection[1][1], shadowProjection[2][2]) * shadowView + shadowProjection[3].xyz;
}

#ifndef HELIOS_SHADOW_VERTEX
// Squared distance keeps more contrast in the middle of the transition.
// Cutout fragments already know d² and need no square root for this test.
float shadowFadeSquared(float d2) {
    return smoothstep(shadowFadeStart * shadowFadeStart, shadowFadeEnd * shadowFadeEnd, d2);
}

float shadowFade(float d) {
    #ifdef HELIOS_VERTEX_LIGHT
    return shadowFadeSquared(d * d);
    #else
    return smoothstep(shadowFadeStart, shadowFadeEnd, d);
    #endif
}

float filterProjectedShadow(sampler2DShadow shadowSampler, vec3 shadowCoord, bool outside,
                            float fade, vec2 fragCoordXY, float skyLight, bool singleTap) {
    float fallback = distantSunVisibility(skyLight);
    #if SHADOW_QUALITY == 0
        // Let the hardware filter four depth comparisons in one lookup.
        float vis = texture(shadowSampler, shadowCoord);
        return mix(vis, fallback, outside ? 1.0 : fade);
    #else
    if (outside) return fallback;
    float vis = 0.0;
    if (singleTap) {
        vis = texture(shadowSampler, shadowCoord);
    } else {
        #if SHADOW_QUALITY == 1
            // 2-tap rotated diagonal PCF with IGN (soft & half the cost of 4-tap)
            float angle = ign(fragCoordXY) * TAU;
            vec2 o1 = vec2(cos(angle), sin(angle)) * (1.0 / float(shadowMapResolution));
            vis  = texture(shadowSampler, vec3(shadowCoord.xy + o1, shadowCoord.z));
            vis += texture(shadowSampler, vec3(shadowCoord.xy - o1, shadowCoord.z));
            vis *= 0.5;
        #else
            // 4-tap rotated diamond PCF (Cinema preset)
            float angle = ign(fragCoordXY) * TAU;
            float s = sin(angle);
            float c = cos(angle);
            float radius = 1.25 / float(shadowMapResolution);
            vec2 o1 = vec2( c,  s) * radius;
            vec2 o2 = vec2(-s,  c) * radius;
            vis += texture(shadowSampler, vec3(shadowCoord.xy + o1, shadowCoord.z));
            vis += texture(shadowSampler, vec3(shadowCoord.xy - o1, shadowCoord.z));
            vis += texture(shadowSampler, vec3(shadowCoord.xy + o2, shadowCoord.z));
            vis += texture(shadowSampler, vec3(shadowCoord.xy - o2, shadowCoord.z));
            vis *= 0.25;
        #endif
    }

    return mix(vis, fallback, fade);
    #endif
}

float filterShadowMap(sampler2DShadow shadowSampler, vec3 shadowNdc, float fade,
                      vec2 fragCoordXY, float skyLight, bool singleTap) {
    const float resScale = (shadowDistance / (48.0 * shadowFocus)) * (1024.0 / float(shadowMapResolution));
    float warp = getShadowDistortFactor(shadowNdc.xy);
    vec2 centered = shadowNdc.xy * (0.5 / warp);
    float depth = shadowNdc.z * 0.25 + 0.5 - (0.00028 * resScale) * warp * warp;
    vec3 shadowCoord = vec3(centered + 0.5, depth);
    bool outside = max(abs(centered.x), abs(centered.y)) >= 0.498 || abs(shadowNdc.z) >= 1.9996;
    return filterProjectedShadow(shadowSampler, shadowCoord, outside, fade, fragCoordXY, skyLight, singleTap);
}

float sampleShadowMap(sampler2DShadow shadowSampler, vec3 playerPos, float distFromPlayer, vec3 worldNormal, vec3 lightDirWorld, vec2 fragCoordXY, float skyLight, bool allowBackface, bool singleTap) {
    if (skyLight <= 0.14) return 0.0;
    float NdotL = dot(worldNormal, lightDirWorld);
    if (!allowBackface && NdotL <= 0.015) return 0.0;
    if (distFromPlayer >= shadowFadeEnd) return distantSunVisibility(skyLight);

    vec3 ndc = projectCaster(playerPos, distFromPlayer, worldNormal, lightDirWorld, NdotL, allowBackface);
    return filterShadowMap(shadowSampler, ndc, shadowFade(distFromPlayer), fragCoordXY, skyLight, singleTap);
}
#endif
#endif

#if defined(IS_IRIS) && defined(TORCH_FLICKER)
// Shared across all lit surfaces and updated by the Iris expression engine.
uniform float heliosFireWave;
#endif

#include "/lib/lamps.glsl"

#ifdef HANDHELD_LIGHT
uniform int heldItemId;
uniform int heldItemId2;
#endif

// Keep the lightmap falloff. A held light contributes only the
// missing intensity, preserving the hue of stronger placed lights.
vec3 localLighting(float blockLight, vec3 tint, vec3 playerPos, vec3 normal,
                   int held1, int held2, float timeSec) {
    float bl = saturate(blockLight);
    float block = bl * bl * (0.86 * bl + 0.67);
    vec3 light = tint * block;
    #ifdef HANDHELD_LIGHT
    int level = max(held1, held2);
    if (level > 0) {
        float radius = float(level) * 1.15;
        float d2 = dot(playerPos, playerPos);
        if (d2 < radius * radius) {
            float inv = inversesqrt(max(d2, 1e-8));
            float atten = 1.0 - d2 * inv / radius;
            float facing = d2 > 1e-6 ? mix(0.45, 1.0, saturate(dot(normal, -playerPos) * inv)) : 0.85;
            float hand = atten * atten * (float(level) * 0.096) * facing;
            if (hand > block) {
                int id = held1 >= held2 ? heldItemId : heldItemId2;
                light += lampTint(id) * (hand - block);
            }
        }
    }
    #endif
    #ifdef TORCH_FLICKER
        #ifdef IS_IRIS
        light *= 0.985 + 0.015 * heliosFireWave;
        #else
        light *= 0.985 + 0.015 * sin(timeSec * 6.5 + sin(timeSec * 11.3));
        #endif
    #endif
    return light;
}

vec3 computeArtificialLight(float blockLight, vec3 playerPos, vec3 worldNormal,
                            int held1, int held2, float timeSec) {
    #ifdef HELIOS_SURFACE_TINT
    return localLighting(blockLight, vLampTint, playerPos, worldNormal, held1, held2, timeSec);
    #else
    return localLighting(blockLight, fireTint, playerPos, worldNormal, held1, held2, timeSec);
    #endif
}

// Wet ground specular shine during rain
vec3 computeRainWetness(vec3 albedo, vec3 worldNormal, vec3 worldDir, vec3 zenithCol, vec3 horizonCol, float skyLight, float wetnessAmt, inout vec3 albedoOut) {
    albedoOut = albedo;
    #ifdef WET_GROUND_RAIN
    if (wetnessAmt > 0.01 && skyLight > 0.75 && worldNormal.y > 0.55) {
        float wetMask = wetnessAmt * smoothstep(0.75, 0.95, skyLight) * smoothstep(0.55, 0.85, worldNormal.y);
        albedoOut *= mix(1.0, 0.70, wetMask);
        float NdotV = saturate(dot(worldNormal, -worldDir));
        float f = fresnelSchlick(NdotV, 0.045) * wetMask * 0.65;
        vec3 reflCol = mix(horizonCol, zenithCol, 0.25);
        return reflCol * f;
    }
    #endif
    return vec3(0.0);
}

vec3 caveAmbient(float hemi, float wallContrast, float nightVis) {
    vec3 floorLight = vec3(0.015, 0.017, 0.021) * (CAVE_BRIGHTNESS / 0.08);
    return floorLight * ((0.84 + 0.26 * hemi) * wallContrast) + vec3(0.45, 0.50, 0.58) * nightVis;
}

// Shared by vertex-lit terrain, entities, water, held items and the
// detailed terrain path. Neutral ground bounce fills outdoor shadows.
vec3 surfaceAmbient(vec3 normal, float sky, vec3 zenith, vec3 horizon,
                    float day, float rain, float nightVis) {
    float storm = saturate(thunderStrength) * rain;
    float hemi = normal.y * 0.5 + 0.5;
    float side = 1.0 - (0.10 + day * 0.08 * (1.0 - rain * 0.35)) * abs(normal.x);
    vec3 rainGround = vec3(0.085, 0.098, 0.115) * mix(1.0, 0.55, storm);
    vec3 dayGround  = mix(vec3(0.27, 0.235, 0.20), rainGround, rain);
    vec3 ground = mix(vec3(0.008, 0.011, 0.018) * NIGHT_BRIGHTNESS, dayGround, day);
    vec3 skyFill = mix(zenith, horizon, 0.45);
    skyFill = mix(skyFill, vec3(0.39, 0.40, 0.42), 0.47 * day * (1.0 - rain));
    vec3 overcastFill = vec3(0.30, 0.345, 0.41) * mix(1.0, 0.52, storm);
    skyFill = mix(skyFill, overcastFill, rain * day * 0.78);
    vec3 ambient = mix(ground, skyFill, 0.25 + 0.75 * hemi);
    float scale = mix(0.52, 0.46, day * SHADOW_STRENGTH);
    scale = mix(scale, mix(0.95, 1.15, day), rain * 0.85);
    return ambient * (side * scale * sky * sky) + caveAmbient(hemi, side, nightVis);
}

// Reduce the contribution of local lights in open daylight. Keep full
// strength underground and at night, including when holding a torch.
float localLightScale(float ao, float sky, float day) {
    return (0.75 + 0.25 * ao) * (1.0 - 0.42 * day * sky * sky);
}

vec3 lampEmission(vec3 lit, vec3 albedo, int id) {
    // Preserve dark handles, frames and unlit parts of textured blocks.
    float peak = max(albedo.r, max(albedo.g, albedo.b));
    float mask = smoothstep(0.27, 0.83, peak);
    if (id == 10021) mask *= smoothstep(0.03, 0.18, albedo.r - albedo.b);
    vec3 tint = lampCore(id);
    // The core keeps some texture detail even under white daylight.
    vec3 core = tint * (peak * 0.80 + albedo * 0.20);
    return mix(lit, core, mask);
}

vec3 applyEmission(vec3 lit, vec3 albedoLinear, int matId) {
    if (matId >= 10010) {
        if (isLamp(matId)) lit = lampEmission(lit, albedoLinear, matId);
        #ifdef EMISSIVE_ORES
        else if (matId == 10012) {
            float chroma = max(max(albedoLinear.r, albedoLinear.g), albedoLinear.b) - min(min(albedoLinear.r, albedoLinear.g), albedoLinear.b);
            float oreMask = smoothstep(0.05, 0.22, chroma) + smoothstep(0.45, 0.75, luma(albedoLinear)) * 0.35;
            lit += albedoLinear * saturate(oreMask) * 1.15;
        }
        #endif
    }

    return lit;
}

// Main Overworld surface lighting (accepts precomputed vertex-hoisted sky/direct colors!)
vec3 shadeOverworldSurface(
    vec3 albedoLinear,
    vec3 worldNormal,
    vec3 playerPos,
    vec3 worldDir,
    vec2 lmCoord,
    float vanillaAO,
    float shadowVis,
    int matId,
    vec3 lightDir,
    vec3 directColor,
    vec3 zenithCol,
    vec3 horizonCol,
    float dayAmt,
    float rainAmt,
    int held1,
    int held2,
    float wetnessAmt,
    float nightVis,
    float timeSec
) {
    float blockLight = saturate(lmCoord.x);
    float skyLight   = saturate(lmCoord.y);

    #ifdef TERRAIN_SOLID
    bool isLeaves  = false;
    bool isFoliage = false;
    #else
    bool isLeaves  = (matId == 10002);
    bool isPlant   = (matId == 10003 || matId == 10004 || matId == 10006 || matId == 10007);
    bool isFoliage = isLeaves || isPlant;
    #endif

    vec3 wetSpec = vec3(0.0);
    if (!isFoliage) {
        wetSpec = computeRainWetness(albedoLinear, worldNormal, worldDir, zenithCol, horizonCol, skyLight, wetnessAmt, albedoLinear);
    }

    vec3 ambient = surfaceAmbient(worldNormal, skyLight, zenithCol, horizonCol, dayAmt, rainAmt, nightVis);
    float sunAccess = smoothstep(0.14, 0.63, skyLight);
    float effShadow = mix(1.0, shadowVis, SHADOW_STRENGTH) * sunAccess;

    vec3 directLight = vec3(0.0);
    vec3 sssContrib  = vec3(0.0);
    // Skip dot/smoothstep/SSS completely in caves & full shadows!
    if (effShadow > 0.001) {
        float NdotL = dot(worldNormal, lightDir);
        // Smooth grazing fade eliminates remaining shadow-acne fringes on near-parallel cliff walls
        float diffuse = max(NdotL, 0.0) * smoothstep(0.015, 0.11, NdotL);
        #ifndef TERRAIN_SOLID
        if (isFoliage) {
            diffuse = saturate(NdotL * 0.55 + 0.45);
            #ifdef FOLIAGE_SSS
            float dL = saturate(dot(worldDir, lightDir));
            float backLight = (dL * dL) * (dL * dL);
            float sssMask = shadowVis * sunAccess * (0.30 + 0.70 * backLight);
            sssContrib = albedoLinear * directColor * sssMask * (isLeaves ? 0.36 : 0.44);
            #endif
        }
        #endif
        directLight = directColor * (diffuse * effShadow);
    }

    vec3 artLight = computeArtificialLight(blockLight, playerPos, worldNormal, held1, held2, timeSec);

    float aoAmt = mix(0.35, 1.0, saturate(vanillaAO));
    // Strengthen daylight contact shading while retaining the cave floor.
    float sunAO = mix(0.65 - 0.40 * dayAmt, 1.0, aoAmt);
    vec3 naturalLight = ambient * aoAmt
                      + directLight * sunAO;
    vec3 warmLight    = artLight * localLightScale(aoAmt, skyLight, dayAmt);

    // Subtle Purkinje shift at night away from warm torches: turns neon-green midnight grass into cinematic moonlight!
    vec3 litAlbedo = albedoLinear;
    float darkNightMask = (1.0 - dayAmt) * saturate(skyLight * 4.0) * (1.0 - saturate(blockLight * 2.2)) * (1.0 - nightVis);
    if (darkNightMask > 0.02) {
        float lum = luma(litAlbedo);
        litAlbedo = mix(litAlbedo, vec3(lum * 0.88, lum * 0.96, lum * 1.12), darkNightMask * 0.32);
    }

    vec3 lit = litAlbedo * naturalLight + albedoLinear * warmLight + sssContrib * aoAmt + wetSpec * aoAmt;

    // Single fast branch skips all 4 special-material checks for 99% of terrain blocks (matId == 0)!
    if (matId >= 10005) {
        if (matId == 10005) {
            float NdotV = max(dot(worldNormal, -worldDir), 0.02);
            float f = fresnelSchlick(NdotV, 0.04) * 0.35 * smoothstep(0.1, 0.7, skyLight);
            lit = mix(lit, mix(horizonCol, zenithCol, 0.4), f);
        }
    }
    lit = applyEmission(lit, albedoLinear, matId);

    return lit;
}

#ifdef DIM_NETHER
#include "/lib/nether.glsl"

vec3 netherEmission(vec3 lit, vec3 albedo, int id) {
    #ifdef COLORED_LAMPS
    if (id == 10010) {
        // Lava, fire and magma share this family. The animated texture
        // supplies both the cooler crust and the hottest golden channels.
        float heat = saturate(albedo.g * 1.55);
        float core = smoothstep(0.13, 0.77, albedo.r);
        vec3 molten = vec3(1.55, 0.063, 0.003) + vec3(2.36, 0.65, 0.028) * heat;
        molten += vec3(1.1, 0.64, 0.185) * (heat * heat * heat);
        return mix(lit, molten * albedo.r, core);
    }
    #endif
    if (isLamp(id)) return lampEmission(lit, albedo, id);
    #ifdef EMISSIVE_ORES
    if (id == 10012) return lit + albedo * 0.85;
    #endif
    return lit;
}

vec3 shadeNetherSurface(vec3 albedo, vec3 normal, vec3 pos, vec2 lightmap, float ao,
                        int id, vec3 haze, int held1, int held2, float nightVis, float timeSec) {
    vec3 light = netherIrradiance(normal, ao, lightmap.x, haze, nightVis);
    light += computeArtificialLight(lightmap.x, pos, normal, held1, held2, timeSec);
    return netherEmission(albedo * light, albedo, id);
}
#endif

#ifdef DIM_END
// The eclipse lights the upper faces. A dim violet fill separates the
// undersides of distant islands from the void. Only a faint bounce from
// flashes reaches the stone, independent of local lighting and emission.
vec3 endIrradiance(vec3 normal, float ao, float nightVis, float endFlash) {
    // Lift the key above the visible disc to keep the tops of bridges readable.
    const vec3 keyDir = normalize(END_ORB + vec3(0.0, 0.39, 0.0));
    float key = saturate(dot(normal, keyDir));
    vec3 direct = vec3(0.51, 0.419, 0.705) + vec3(0.047, 0.021, 0.072) * saturate(endFlash);
    vec3 fill = vec3(0.101, 0.074, 0.227) + normal.y * vec3(0.041, 0.040, 0.039);
    fill += vec3(0.009, 0.016, 0.042) * saturate(normal.x);
    float occlusion = mix(0.40, 1.0, saturate(ao));
    return (fill + vec3(0.45) * nightVis) * occlusion +
           direct * (key * mix(0.65, 1.0, occlusion));
}

vec3 shadeEndSurface(vec3 albedoLinear, vec3 worldNormal, vec3 playerPos, vec2 lmCoord, float vanillaAO, int matId, int held1, int held2, float nightVis, float endFlash, float timeSec) {
    vec3 irradiance = endIrradiance(worldNormal, vanillaAO, nightVis, endFlash);
    irradiance += computeArtificialLight(lmCoord.x, playerPos, worldNormal, held1, held2, timeSec);
    vec3 lit = albedoLinear * irradiance;
    if (isLamp(matId)) lit = lampEmission(lit, albedoLinear, matId);
    return lit;
}
#endif

#endif // HELIOS_LIGHTING_GLSL
