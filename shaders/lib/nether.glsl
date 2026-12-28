// Helios GT - Nether atmosphere in linear light.
#ifndef HELIOS_NETHER_GLSL
#define HELIOS_NETHER_GLSL

uniform float heliosCrimson;
uniform float heliosWarped;
uniform float heliosSoul;
uniform float heliosBasalt;

// Iris smooths the weights across biome borders. Keep a share of the
// game's fog color for resource packs and dimensions with custom biomes.
vec3 netherHaze(vec3 nativeFog) {
    const vec3 wastes = vec3(0.235, 0.051, 0.021);
    vec3 color = wastes
        + heliosCrimson * (vec3(0.197, 0.025, 0.067) - wastes)
        + heliosWarped  * (vec3(0.020, 0.133, 0.142) - wastes)
        + heliosSoul    * (vec3(0.015, 0.127, 0.228) - wastes)
        + heliosBasalt  * (vec3(0.098, 0.085, 0.129) - wastes);
    // If a loader has no biome identifiers, retain the native cold tint.
    vec3 custom = vec3(0.031, 0.018, 0.023) + nativeFog * vec3(0.96, 1.02, 1.18);
    float weighted = saturate(heliosCrimson + heliosWarped + heliosSoul + heliosBasalt);
    float cool = saturate((max(nativeFog.g, nativeFog.b) - nativeFog.r) * 10.0);
    float fallback = cool * (1.0 - weighted);
    return max(mix(color * 0.91 + nativeFog * 0.09, custom, fallback), vec3(0.003));
}

// A cool, sooty vault above a luminous horizon. The same curve closes
// the silhouette of distant chunks and fills gaps between them.
vec3 netherBackdrop(vec3 haze, float rayY) {
    float vault = saturate(rayY * 1.36);
    float low = saturate(-rayY * 1.70);
    vec3 roof = haze * vec3(0.115, 0.110, 0.195) + vec3(0.004, 0.002, 0.009);
    return mix(haze, roof, vault * (2.0 - vault)) + haze * vec3(0.38, 0.22, 0.13) * low;
}

const vec3 netherLavaFog = vec3(0.67, 0.053, 0.004);

// Premultiplied scattering and transmission. No history or depth buffer.
vec4 netherMist(vec3 pos, float cameraY, float farPlane, vec3 haze, int fluid, float dark) {
    float d2 = dot(pos, pos);
    float inv = inversesqrt(max(d2, 1e-8));
    float dist = d2 * inv;
    float visibility = 1.0;
    vec3 color = netherBackdrop(haze, pos.y * inv);
    if (fluid == 2) {
        color = netherLavaFog;
        visibility = exp2(-dist * 1.38);
    } else {
        #ifdef ATMOSPHERIC_FOG
        // More suspended ash near the lava sea. Sample halfway along the ray.
        float low = saturate((48.0 - cameraY - 0.5 * pos.y) * 0.052);
        float density = 0.015 + 0.008 * low + 0.005 * heliosBasalt;
        float path = max(dist - 2.5, 0.0) * (FOG_DENSITY * density);
        visibility = 1.0 / (1.0 + path + 0.54 * path * path);
        #endif
        #ifdef BORDER_FOG
        visibility *= 1.0 - smoothstep(0.64 * farPlane, 0.985 * farPlane, dist);
        #endif
    }
    vec4 layer = vec4(color * (1.0 - visibility), visibility);
    if (dark > 0.001)
        layer = mix(layer, vec4(0.004, 0.002, 0.002, 0.0), saturate(dark) * smoothstep(2.0, 12.0, dist));
    return layer;
}

#ifdef ATMOSPHERIC_FOG
// A low layer of illuminated ash, strongest in the middle distance.
// Fade it at both ends so the far edge agrees with the background.
void netherAsh(inout vec4 mist, vec3 pos, vec3 haze, float block, float timeSec, float dark) {
    if (pos.y >= 50.0 || mist.a >= 1.0 || mist.a <= 0.0) return;
    float weight = mist.a * (1.0 - mist.a) * (1.0 - saturate(dark));
    float low = saturate((50.0 - pos.y) * 0.05);
    float a = dot(pos, vec3(0.143, 0.62, -0.089)) + timeSec * (TAU / 50.0);
    float b = dot(pos, vec3(0.071, -0.29, 0.181)) - timeSec * (TAU / 75.0);
    float wisp = 1.0 + 0.37 * sin(a) + 0.27 * sin(b);
    vec3 ember = vec3(0.196, 0.045, 0.003) * saturate(1.0 - 0.86 * heliosSoul - 0.78 * heliosWarped);
    vec3 litAsh = haze * 0.59 + ember * (0.35 + 1.65 * block * block);
    mist.rgb += litAsh * (low * wisp * weight);
}
#endif

// Scattering near a lit surface is additive. The lightmap provides
// the falloff, so the glow stays attached to lit geometry off screen.
vec3 netherScatter(vec3 haze, float block, vec3 normal) {
    float strength = block * block * (0.62 + 0.38 * saturate(-normal.y));
    vec3 color = vec3(0.032, 0.010, 0.0024) + haze * 0.077;
    color += heliosSoul * vec3(-0.025, 0.022, 0.044);
    return color * strength;
}

vec3 netherIrradiance(vec3 n, float ao, float block, vec3 haze, float nightVis) {
    // Open faces pick up cool diffuse light. Downward faces can catch
    // reflected heat only where Minecraft reports actual block light.
    float upward = saturate(n.y);
    float lip = saturate(-n.y);
    float side = 1.0 - 0.18 * abs(n.x);
    vec3 fill = vec3(0.092, 0.082, 0.110) + haze * 0.33;
    vec3 top = vec3(0.117, 0.104, 0.134) + haze * 0.12;
    vec3 ambient = (fill + upward * top) * (side - 0.29 * lip);
    vec3 bounce = vec3(0.49, 0.150, 0.047) * (block * block * (0.12 + 0.88 * lip));
    return (ambient + bounce + vec3(0.45) * nightVis) * mix(0.40, 1.0, saturate(ao));
}

#endif
