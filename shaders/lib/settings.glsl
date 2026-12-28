// ============================================================================
// Helios GT - User Configurable Settings
// Tuned out-of-the-box for NVIDIA GeForce GT 710 (1 GB VRAM, OpenGL 3.30)
// ============================================================================

#ifndef HELIOS_SETTINGS_GLSL
#define HELIOS_SETTINGS_GLSL

// --- Shadows ---
#define ENABLE_SHADOWS
const int   shadowMapResolution = 512;  // [512 1024 2048]
const float shadowDistance      = 32.0; // [24.0 28.0 32.0 40.0 48.0 64.0 80.0 96.0 128.0]
#define SHADOW_QUALITY 0 // [0 1 2]
#define SHADOW_STRENGTH 0.90 // [0.40 0.50 0.60 0.70 0.75 0.80 0.85 0.88 0.90 0.95 1.00]
// #define PIXELATED_SHADOWS
// #define GRASS_SHADOWS
#define ENTITY_SHADOWS 0 // [0 1]

// --- Sky & Atmosphere ---
const float sunPathRotation = -32.0; // [-60.0 -45.0 -38.0 -32.0 -25.0 -15.0 0.0 15.0 25.0 32.0 45.0]
#define FAST_SKY
// #define GODRAYS
#define GODRAYS_STRENGTH 0.85 // [0.20 0.40 0.60 0.75 0.85 1.00 1.25 1.50]
#define GODRAYS_SAMPLES 5 // [4 5 6 8 10 12]
#define CLOUD_STYLE 1 // [0 1 2]
#define CLOUD_COVERAGE 0.58 // [0.25 0.35 0.42 0.48 0.52 0.58 0.65 0.75]
#define CLOUD_BRIGHTNESS 0.95 // [0.70 0.85 0.95 1.00 1.05 1.15 1.25 1.40]
#define ATMOSPHERIC_FOG
#define FOG_DENSITY 0.80 // [0.40 0.60 0.80 1.00 1.25 1.50 2.00]
#define BORDER_FOG
#define STARS_STRENGTH 1.00 // [0.00 0.50 0.75 1.00 1.25 1.50 2.00]

// --- Water & Reflections ---
// #define WATER_SSR
#define SSR_STEPS 6 // [4 6 8 10 12 16]
#define WATER_WAVES
#define WATER_WAVE_STRENGTH 1.00 // [0.25 0.50 0.75 1.00 1.25 1.50 1.75]
// #define WATER_REFRACTION
// #define WATER_CAUSTICS
#define WATER_REFLECTION 1.00 // [0.00 0.25 0.50 0.75 0.85 1.00 1.15 1.25]
#define WATER_CLARITY 1.00 // [0.50 0.75 1.00 1.25 1.50 1.75]
// #define WET_GROUND_RAIN

// --- Lighting & Foliage ---
#define FAST_TERRAIN
// #define FOLIAGE_SSS
// #define WAVING_FOLIAGE
#define HANDHELD_LIGHT
#define TORCH_WARMTH 1.00 // [0.50 0.75 1.00 1.25 1.50]
#define TORCH_FLICKER
#define COLORED_LAMPS
#define LAMP_SPILL
#ifdef LAMP_SPILL
    #if defined(IRIS_FEATURE_CUSTOM_IMAGES) && defined(ENABLE_SHADOWS) && defined(DIM_OVERWORLD) && defined(COLORED_LAMPS)
        #define HELIOS_LAMP_FIELD
    #endif
#endif
#define EMISSIVE_ORES
#define NIGHT_BRIGHTNESS 1.00 // [0.40 0.60 0.80 1.00 1.25 1.50 1.80 2.20]
#define CAVE_BRIGHTNESS 0.12 // [0.02 0.04 0.06 0.08 0.12 0.16 0.22 0.30]

// --- Camera & Post Processing ---
#define COLOR_TEMPERATURE 2 // [0 1 2 3 4]
#define TONEMAP_MODE 4 // [1 2 3 4]
// #define BLOOM_GLOW
#define BLOOM_STRENGTH 0.38 // [0.10 0.20 0.30 0.38 0.50 0.65 0.80 1.00]
#define EXPOSURE 1.12 // [0.75 0.85 0.95 1.00 1.06 1.12 1.20 1.30 1.45 1.60]
#define SATURATION 1.00 // [0.70 0.85 0.95 1.00 1.06 1.12 1.20 1.30]
#define VIBRANCE 1.00 // [0.80 0.90 1.00 1.08 1.10 1.18 1.28 1.40 1.55]
#define CONTRAST 1.00 // [0.85 0.92 0.98 1.00 1.02 1.04 1.08 1.14 1.20]
// #define VIGNETTE
#define DITHERING

// --- Iris Const Directives (read by Iris pipeline loader) ---
const float shadowDistanceRenderMul  = 0.90;
const bool  shadowHardwareFiltering0 = true;
const float ambientOcclusionLevel    = 1.0;
const float wetnessHalflife          = 90.0;
const float drynessHalflife          = 140.0;
const float eyeBrightnessHalflife    = 6.0;

// Rain reflections and foliage scattering require per-pixel light.
#ifdef FAST_TERRAIN
    #if defined(DIM_OVERWORLD) && !defined(WET_GROUND_RAIN) && !defined(FOLIAGE_SSS)
        #define HELIOS_VERTEX_LIGHT
        #ifndef TERRAIN_SOLID
            #define HELIOS_VERTEX_FOG
        #endif
    #endif
#endif

#if defined(DIM_OVERWORLD) && defined(FAST_SKY) && !defined(WATER_SSR) && !defined(WATER_REFRACTION) && !defined(WATER_CAUSTICS)
    #define HELIOS_FAST_WATER
#endif

// Keep the last receivers inside the caster culling radius. One common
// fade for terrain, entities and water prevents seams at their boundaries.
#ifdef HELIOS_VERTEX_LIGHT
    const float shadowIntervalSize = 1.0;
    const float shadowFadeStart = 0.4375 * shadowDistance;
    const float shadowFadeEnd   = 0.8750 * shadowDistance;
#else
    const float shadowFadeStart = 0.72 * shadowDistance;
    const float shadowFadeEnd   = 0.89 * shadowDistance;
#endif

#endif // HELIOS_SETTINGS_GLSL
