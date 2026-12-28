// Light colors are linear RGB, tuned through Natural GT. The amber reference
// approximates a 2000 K flame after display mapping.
#ifndef HELIOS_LAMPS_GLSL
#define HELIOS_LAMPS_GLSL

// Cap only the blue slope near zero for the warmest slider settings.
const vec3 fireTint = vec3(1.0) + (vec3(2.28, 0.54, 0.063) - vec3(1.0))
                    * vec3(TORCH_WARMTH, TORCH_WARMTH, min(TORCH_WARMTH, 1.05));

vec3 lampTint(int id) {
    #ifdef COLORED_LAMPS
    if (id == 10014) return vec3(0.10, 1.17, 1.96); // soul
    if (id == 10015) return vec3(0.18, 1.35, 0.66); // copper flame
    if (id == 10016) return vec3(2.54, 0.075, 0.035); // redstone
    if (id == 10011) return vec3(0.60, 1.13, 1.34); // sea lantern
    if (id == 10017) return vec3(1.34, 0.48, 2.12); // portal / amethyst
    if (id == 10018) return vec3(1.80, 0.84, 0.26); // incandescent bulb
    if (id == 10019) return vec3(0.61, 1.28, 0.49); // verdant
    if (id == 10020) return vec3(1.28, 0.90, 1.52); // pearl
    if (id == 10010) return vec3(2.46, 0.46, 0.052); // lava
    #endif
    return fireTint;
}

// A little extra chroma in the source compensates for highlight compression.
vec3 lampCore(int id) {
    vec3 tint = lampTint(id);
    return tint * (0.39 + tint * 0.54);
}

bool isLamp(int id) {
    return id >= 10010 && id <= 10021 && id != 10012;
}

#endif
