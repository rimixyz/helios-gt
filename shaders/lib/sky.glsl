// ============================================================================
// Helios GT - Physically Inspired Sky, Sun, Moon, Stars, 2D Lit Clouds & Fog
// Zero volumetric loops; aligned 100% with shadowLightPosition at sunHeight=0.
// ============================================================================

#ifndef HELIOS_SKY_GLSL
#define HELIOS_SKY_GLSL

const vec3 DAY_SUN = vec3(1.94, 1.86, 1.72);
const vec3 NIGHT_MOON = vec3(0.055, 0.085, 0.165) * NIGHT_BRIGHTNESS;
const vec3 DAY_ZENITH = vec3(0.036, 0.163, 0.620);
const vec3 NIGHT_ZENITH = vec3(0.0018, 0.0038, 0.0115) * NIGHT_BRIGHTNESS;
const vec3 DAY_HORIZON = vec3(0.285, 0.492, 0.746);
const vec3 NIGHT_HORIZON = vec3(0.0055, 0.0110, 0.0265) * NIGHT_BRIGHTNESS;

struct SkyTime {
    vec3  sunDir;
    vec3  moonDir;
    vec3  lightDir;
    float sunHeight;
    float dayAmt;
    float nightAmt;
    float sunsetAmt;
    float rainAmt;
};

SkyTime computeSkyTime(vec3 sunPosView, vec3 moonPosView, vec3 shadowLightPosView, mat4 mvInv, float rain) {
    SkyTime st;
    mat3 rotInv  = mat3(mvInv);
    st.sunDir    = safeNormalize(rotInv * sunPosView, vec3(0.0, 1.0, 0.0));
    // Sun & moon are exact opposites in Minecraft -> saves 1 mat3*vec3 + inversesqrt per vertex!
    st.moonDir   = -st.sunDir;
    // Matches Iris shadowModelView switch exactly at sunHeight == 0.0!
    st.lightDir  = safeNormalize(rotInv * shadowLightPosView, st.sunDir);
    st.sunHeight = st.sunDir.y;
    st.rainAmt   = saturate(rain);

    st.dayAmt    = smoothstep(-0.06, 0.22, st.sunHeight);
    st.nightAmt  = 1.0 - smoothstep(-0.18, 0.06, st.sunHeight);
    st.sunsetAmt = saturate(1.0 - abs(st.sunHeight - 0.04) * 4.4) * (1.0 - st.rainAmt * 0.85);
    return st;
}

vec3 getSunLightColor(SkyTime st) {
    float storm    = saturate(thunderStrength) * st.rainAmt;
    vec3 noonCol   = DAY_SUN;
    vec3 sunsetCol = vec3(2.42, 1.52, 0.91);
    vec3 rainCol   = vec3(0.18, 0.21, 0.26) * mix(1.0, 0.35, storm);
    vec3 col = mix(noonCol, sunsetCol, st.sunsetAmt);
    col = mix(col, rainCol, st.rainAmt * 0.96);
    // Exact zero at sunHeight == 0.0 -> zero 180-deg twilight shadow pop!
    float fade = smoothstep(0.0, 0.11, st.sunHeight);
    return col * fade;
}

vec3 getMoonLightColor(SkyTime st) {
    // Realistic silver-blue moonlight (~4.5x darker than daytime so midnight actually feels like midnight!)
    float storm  = saturate(thunderStrength) * st.rainAmt;
    vec3 moonCol = NIGHT_MOON;
    moonCol = mix(moonCol, vec3(0.014, 0.019, 0.030) * mix(1.0, 0.55, storm) * NIGHT_BRIGHTNESS, st.rainAmt * 0.90);
    float fade = smoothstep(0.0, 0.11, -st.sunHeight);
    return moonCol * fade;
}

vec3 getZenithColor(SkyTime st) {
    float storm    = saturate(thunderStrength) * st.rainAmt;
    vec3 dayZen    = DAY_ZENITH;
    vec3 sunsetZen = vec3(0.062, 0.102, 0.315);
    vec3 nightZen  = NIGHT_ZENITH;
    vec3 rainZen   = vec3(0.058, 0.072, 0.095) * mix(1.0, 0.45, storm) * mix(1.0, 0.11 * NIGHT_BRIGHTNESS, st.nightAmt);

    vec3 c = mix(nightZen, dayZen, st.dayAmt);
    c = mix(c, sunsetZen, st.sunsetAmt * 0.78);
    c = mix(c, rainZen, st.rainAmt * 0.98);
    return c;
}

vec3 getHorizonColor(SkyTime st) {
    float storm    = saturate(thunderStrength) * st.rainAmt;
    vec3 dayHor    = DAY_HORIZON;
    vec3 sunsetHor = vec3(0.995, 0.490, 0.295);
    vec3 nightHor  = NIGHT_HORIZON;
    vec3 rainHor   = vec3(0.145, 0.168, 0.198) * mix(1.0, 0.48, storm) * mix(1.0, 0.12 * NIGHT_BRIGHTNESS, st.nightAmt);

    vec3 c = mix(nightHor, dayHor, st.dayAmt);
    c = mix(c, sunsetHor, st.sunsetAmt * 0.92);
    c = mix(c, rainHor, st.rainAmt * 0.98);
    return c;
}

// Compute frame-constant 2D cloud lit & shadow colors (hoisted in deferred.vsh!)
void getCloudColors(SkyTime st, out vec3 cLit, out vec3 cDark) {
    float storm    = saturate(thunderStrength) * st.rainAmt;
    vec3 litDay    = vec3(1.20, 1.18, 1.15);
    vec3 darkDay   = vec3(0.28, 0.39, 0.60);
    vec3 litSunset = vec3(1.72, 0.94, 0.58);
    vec3 darkSunset= vec3(0.22, 0.17, 0.34);
    vec3 litNight  = vec3(0.014, 0.022, 0.044) * NIGHT_BRIGHTNESS;
    vec3 darkNight = vec3(0.003, 0.006, 0.014) * NIGHT_BRIGHTNESS;
    // Overcast storm clouds: lighter silver-slate breaks (litRain) vs dark brooding bellies (darkRain)
    float rainNight = mix(1.0, 0.12 * NIGHT_BRIGHTNESS, st.nightAmt);
    vec3 litRain   = vec3(0.205, 0.232, 0.270) * mix(1.0, 0.44, storm) * rainNight;
    vec3 darkRain  = vec3(0.052, 0.062, 0.082) * mix(1.0, 0.40, storm) * rainNight;

    cLit  = mix(litNight, litDay, st.dayAmt);
    cDark = mix(darkNight, darkDay, st.dayAmt);
    cLit  = mix(cLit,  litSunset,  st.sunsetAmt * 0.90);
    cDark = mix(cDark, darkSunset, st.sunsetAmt * 0.85);
    cLit  = mix(cLit,  litRain,    st.rainAmt * 0.96) * CLOUD_BRIGHTNESS;
    cDark = mix(cDark, darkRain,   st.rainAmt * 0.96) * CLOUD_BRIGHTNESS;
}

// Iris interpolates these factors once per frame across biome boundaries.
// Zero is also a safe default in renderers without custom uniforms.
uniform float heliosMarsh;
uniform float heliosReef;
uniform float heliosCold;

// RGB is the scattered light at the horizon. A is optical density in
// inverse blocks. Skylight is a depth cue for lakes at any elevation.
vec4 waterMedium(SkyTime st, float sky, float nightVis) {
    float skyAccess = saturate((sky - 0.02) * 1.18);
    float storm = saturate(thunderStrength) * st.rainAmt;
    float daylight = st.dayAmt * (1.0 - 0.38 * st.rainAmt - 0.31 * storm);
    vec3 water = vec3(0.016, 0.125, 0.220)
               + vec3( 0.050, -0.005, -0.172) * heliosMarsh
               + vec3(-0.002,  0.106,  0.029) * heliosReef
               + vec3( 0.004, -0.047, -0.016) * heliosCold;
    vec3 moon = vec3(0.076, 0.114, 0.157) * NIGHT_BRIGHTNESS;
    vec3 incident = moon * ((1.0 - st.dayAmt) * (1.0 - 0.50 * st.rainAmt)) + daylight;
    vec3 cave = vec3(0.0010, 0.0025, 0.0042) * (CAVE_BRIGHTNESS / 0.08);
    vec3 scatter = mix(cave, water * incident, skyAccess * (0.48 + 0.52 * skyAccess));
    scatter += (water * 0.80 + vec3(0.030, 0.060, 0.075)) * nightVis;
    float density = (0.044 + 0.050 * heliosMarsh - 0.013 * heliosReef + 0.005 * heliosCold);
    density *= (1.34 - 0.34 * skyAccess + skyAccess * (0.17 * st.rainAmt + 0.14 * storm));
    return vec4(scatter, density * (1.0 - 0.59 * nightVis) / WATER_CLARITY);
}

vec3 waterHaze(vec3 scatter, float vertical) {
    return scatter * (1.0 + 0.58 * vertical + 0.52 * max(vertical, 0.0));
}

// Premultiplied haze and transmission. A short clear range keeps fish
// and torch-lit surfaces readable, with a gradual fade in deep water.
vec4 submergedLayer(vec4 medium, float dist, float vertical, float darkEffect) {
    float range = max(dist - 1.15, 0.0) * medium.a;
    float trans = exp2(-range * (1.0 + 0.26 * range));
    vec4 result = vec4(waterHaze(medium.rgb, vertical) * (1.0 - trans), trans);
    if (darkEffect > 0.001) {
        float mask = saturate(smoothstep(2.0, 12.0, dist) * darkEffect);
        result = mix(result, vec4(0.004, 0.004, 0.008, 0.0), mask);
    }
    return result;
}

// Fast 2D stars projected onto upper hemisphere
vec3 computeStars(vec3 worldDir, SkyTime st, float timeSec) {
    float vis = st.nightAmt * (1.0 - st.rainAmt) * STARS_STRENGTH;
    if (vis < 0.02 || worldDir.y < 0.02) return vec3(0.0);

    vec2 p = worldDir.xz / (worldDir.y + 0.24) * 105.0;
    vec2 cell = floor(p);
    vec2 f = fract(p) - 0.5;

    #ifdef FAST_SKY
    // One unfiltered lookup per star cell, wrapped in both directions.
    vec3 starNoise = texelFetch(noisetex, ivec2(cell) & ivec2(noiseTextureResolution - 1), 0).rgb;
    float h = starNoise.r;
    vec2 jitter = starNoise.gb - 0.5;
    #else
    float h = hash12(cell);
    vec2 jitter = vec2(hash12(cell + 13.7), hash12(cell + 47.3)) - 0.5;
    #endif
    vec2 delta = f - jitter * 0.55;
    float d2 = dot(delta, delta);
    // Outside the star its contribution is zero. Skip tint and twinkle.
    if (h < 0.968 || d2 >= 0.16 * 0.16) return vec3(0.0);
    float d = sqrt(d2);
    float star = 1.0 - smoothstep(0.02, 0.16, d);
    float twinkle = 0.72 + 0.28 * sin(timeSec * (1.8 + fract(h * 73.1) * 3.0) + h * 62.8);
    float horizonFade = smoothstep(0.02, 0.22, worldDir.y);

    vec3 starTint = mix(vec3(0.76, 0.87, 1.0), vec3(1.0, 0.92, 0.76), fract(h * 191.7));
    float brightness = mix(0.55, 2.8, pow3((h - 0.968) / 0.032));
    return starTint * star * twinkle * horizonFade * vis * brightness;
}

// The same animated cloud plane drives the sky and the broad reflection.
vec2 cloudPlane(vec3 ray, vec3 cam, float seconds) {
    vec2 wind = seconds * vec2(0.00165, 0.00065);
    return (cam.xz * 0.00072 + wind + ray.xz * (0.126 / (max(ray.y, 0.0) + 0.075))) * 14.0;
}

float cloudDensity(float noiseValue, float rain) {
    float storm = saturate(thunderStrength) * rain;
    float clearEdge = 1.075 - CLOUD_COVERAGE;
    float clearTop  = 0.940 - CLOUD_COVERAGE * 0.36;
    float edge = mix(clearEdge, mix(0.08, -0.05, storm), rain);
    float top  = mix(clearTop,  mix(0.46,  0.32, storm), rain);
    return smoothstep(edge, top, noiseValue);
}

// Directional-lit fluffy 2D FBM clouds (pre-hoisted cLit/cDark + powder rim + horizon melt!)
vec4 computeClouds2D(vec3 worldDir, SkyTime st, vec3 cLit, vec3 cDark, vec3 horizonCol, vec3 camPos, float timeSec, bool reflection) {
    if (worldDir.y <= 0.015) return vec4(0.0);

    #ifdef FAST_SKY
    // Broad cloud banks and a finer, rotated layer. Use bilinear noise
    // for the detail and keep a smooth contour on the large silhouettes.
    vec2 p = cloudPlane(worldDir, camPos, timeSec);
    vec2 detail = mat2(2.96, 2.22, -2.22, 2.96) * p + vec2(17.6, 32.2);
    float shape = filteredNoise(p);
    float fine = textureLod(noisetex, detail / float(noiseTextureResolution), 0.0).r;
    float density = cloudDensity(mix(shape, fine, 0.32), st.rainAmt);
    float sc = saturate(dot(worldDir, st.sunDir));
    float s4 = sqr(sqr(sc));
    float rim = s4 * s4 * (1.0 - density * 0.68);
    float tone = mix(0.21 + shape * 0.47 + fine * 0.32, 0.79 - (shape * 0.47 + fine * 0.32), st.rainAmt);
    vec3 cloud = mix(cDark, cLit, tone);
    cloud += mix(vec3(1.35, 0.92, 0.54), vec3(1.88, 0.86, 0.43), st.sunsetAmt) * (rim * (1.0 - st.rainAmt) * st.dayAmt);
    float horBlend = pow3(1.0 - saturate(worldDir.y)) * mix(0.52, 0.72, st.rainAmt);
    return vec4(mix(cloud, horizonCol, horBlend), density * smoothstep(0.015, 0.21, worldDir.y) * mix(0.88, 0.98, st.rainAmt));
    #else
    float planeDist = 175.0 / (worldDir.y + 0.075);
    vec2 wind = vec2(timeSec * 0.0024, timeSec * 0.0009);
    vec2 uv = camPos.xz * 0.00050 + worldDir.xz * planeDist * 0.00072 + wind;
    bool simple = reflection && SSR_STEPS <= 6;
    float baseNoise = simple ? fbm2(uv * 2.15) : fbm3(uv * 2.15);
    float storm     = saturate(thunderStrength) * st.rainAmt;
    float clearEdge = 1.0 - clamp(CLOUD_COVERAGE, 0.15, 0.88);
    float clearTop  = 1.0 - clamp(CLOUD_COVERAGE, 0.15, 0.88) * 0.34;
    float edge      = mix(clearEdge, mix(0.24, 0.12, storm), st.rainAmt);
    float top       = mix(clearTop,  mix(0.50, 0.36, storm), st.rainAmt);
    float density   = smoothstep(edge, top, baseNoise);
    if (density <= 0.002) return vec4(0.0);

    vec2 lightStep = st.lightDir.xz * 0.055;
    float selfShadow = simple ? (0.38 + 0.58 * density) :
        saturate(1.0 - (fbm2((uv + lightStep) * 2.15) - baseNoise) * 3.6);

    float sunCos = saturate(dot(worldDir, st.sunDir));
    float sc2 = sunCos * sunCos;
    float sc4 = sc2 * sc2;
    float silverLining = (sc4 * sc4 * sc2) * (1.0 - density * 0.62) * (1.0 - st.rainAmt * 0.96) * st.dayAmt;

    // Soft puffy multi-scattering powder edge glow (zero extra octaves!)
    // During rain, thick dense cloud bellies turn dark while thinner breaks glow cool silver-slate.
    float fluffRim = (1.0 - density * 0.65) * 0.16 * (1.0 - st.rainAmt * 0.85);
    float clearShade = saturate(mix(0.28, 1.0, selfShadow) + fluffRim);
    float rainShade  = 1.0 - smoothstep(0.35, 0.64, baseNoise);
    vec3 cloudCol = mix(cDark, cLit, mix(clearShade, rainShade, st.rainAmt));
    cloudCol += mix(vec3(1.35, 0.98, 0.62), vec3(2.10, 0.86, 0.35), st.sunsetAmt) * silverLining * 0.98;

    // Smooth atmospheric melt into distant horizon
    float horBlend = pow3(1.0 - saturate(worldDir.y)) * mix(0.52, 0.72, st.rainAmt);
    cloudCol = mix(cloudCol, horizonCol, horBlend);

    float horizonFade = smoothstep(0.015, 0.19, worldDir.y);
    float alpha = saturate(density * mix(0.88, 0.98, st.rainAmt)) * horizonFade;
    return vec4(cloudCol, alpha);
    #endif
}

#ifdef HELIOS_CLOUD_PREFETCH
// Issue both independent texture reads before evaluating the celestial light.
vec2 cloudSamples(vec3 ray) {
    vec2 p = (vCloudOrigin + ray.xz * (0.126 / (ray.y + 0.075))) * 14.0;
    vec2 detail = mat2(2.96, 2.22, -2.22, 2.96) * p + vec2(17.6, 32.2);
    return vec2(filteredNoise(p), textureLod(noisetex, detail / float(noiseTextureResolution), 0.0).r);
}

vec3 blendSkyClouds(vec3 sky, vec2 noisePair, float y, float h, float sc) {
    float t = saturate((mix(noisePair.x, noisePair.y, 0.32) - vCloudRamp.x) * vCloudRamp.y);
    if (t > 0.0 && y > 0.015) {
        float density = t * t * (3.0 - 2.0 * t);
        float s4 = sqr(sqr(sc));
        float rim = s4 * s4 * (1.0 - density * 0.68);
        vec3 cloud = vCloudDark + vCloudLit * (noisePair.x * 0.47 + noisePair.y * 0.32) + vRimTint * rim;
        float alpha = density * smoothstep(0.015, 0.21, y) * vCloudRamp.z;
        sky = mix(sky, mix(cloud, vHorizonCol, h * vCloudRamp.w), alpha);
    }
    return sky;
}
#endif

vec3 solarGlow(float sc, float horizonFactor, float sunset) {
    float s2 = sc * sc;
    float s4 = s2 * s2;
    float s8 = s4 * s4;
    float s16 = s8 * s8;
    float glow = s4 * sc * (0.22 + 0.20 * sunset)
               + s16 * s16 * s8 * s2 * (0.92 + 0.23 * sunset)
               + s2 * sqrt(sc) * horizonFactor * sunset * 0.95;
    return mix(vec3(1.35, 0.92, 0.54), vec3(1.88, 0.86, 0.43), sunset) * glow;
}

#ifdef HELIOS_SKY_FIRST
vec3 daylightDiscAndHalo(float sc, float horizonFactor) {
    float s2 = sc * sc;
    float s4 = s2 * s2;
    float s8 = s4 * s4;
    float glow = vHaloScale.x * s4 * sc + vHaloScale.y * sqr(sqr(s8)) * s8 * s2
               + vHaloScale.z * s2 * sqrt(sc) * horizonFactor;
    // Below the inner edge of smoothstep the solar disc contributes zero.
    if (sc <= 0.9985) return vHaloTint * glow;
    return vHaloTint * glow + vSunDisc * smoothstep(0.9985, 0.99935, sc);
}
#endif

vec3 moonHaloLight(float moonCos, float visibility) {
    float m = saturate(moonCos);
    float m4 = sqr(sqr(m));
    float m16 = sqr(sqr(m4));
    float halo = (m16 * m16 * m4) * 0.055;
    return vec3(0.24, 0.38, 0.72) * halo * visibility;
}

vec3 moonDiscLight(vec3 ray, float moonCos, float visibility, float horizonFade) {
    if (moonCos <= 0.9989) return vec3(0.0);
    float disc = smoothstep(0.9989, 0.99945, moonCos);
    if (disc <= 0.001) return vec3(0.0);
    float maria = 0.80 + 0.20 * noise2D(ray.xy * 85.0 + ray.zz * 35.0);
    return vec3(1.9, 2.1, 2.5) * maria * disc * visibility * horizonFade;
}

// Complete Overworld Sky (accepts vertex-hoisted zenith, horizon & cloud colors!)
vec3 computeOverworldSky(vec3 worldDir, SkyTime st, vec3 zenith, vec3 horizon, vec3 cloudLit, vec3 cloudDark, vec3 camPos, float timeSec, bool includeCelestial, bool includeClouds) {
    float up = saturate(worldDir.y);
    float horizonFactor = pow3(1.0 - up);

    vec3 sky = mix(zenith, horizon, horizonFactor);

    if (worldDir.y < 0.0) {
        sky = mix(horizon, horizon * 0.38, saturate(-worldDir.y * 3.5));
    }

    // Fade the celestial light under the horizon. Most of the lower half
    // of the early sky pass only needs the background gradient.
    #ifdef FAST_SKY
        if (worldDir.y < -0.12) return sky;
    #endif
    float horizonVis = smoothstep(-0.12, -0.02, worldDir.y);
    float storm = saturate(thunderStrength) * st.rainAmt;
    float sunHaloFade = saturate(1.0 - st.rainAmt * 1.15) * (1.0 - storm);
    float discFade = saturate(1.0 - st.rainAmt * 1.45);
    #ifdef FAST_SKY
    // Skip all night branches together. At this threshold the moon and
    // stars are fully faded out, so both sides use the same visible terms.
    if (st.sunHeight >= 0.06) {
        float sc = saturate(dot(worldDir, st.sunDir));
        #ifdef HELIOS_SKY_FIRST
        sky += daylightDiscAndHalo(sc, horizonFactor) * horizonVis;
        #else
        sky += solarGlow(sc, horizonFactor, st.sunsetAmt) * (horizonVis * sunHaloFade);
        if (includeCelestial && discFade > 0.001) {
            vec3 disc = mix(vec3(14.0, 11.2, 7.6), vec3(15.0, 6.2, 2.2), st.sunsetAmt);
            sky += disc * smoothstep(0.9985, 0.99935, sc) * (horizonVis * discFade);
        }
        #endif
        #ifdef HELIOS_CLOUD_PREFETCH
        if (includeClouds && worldDir.y > 0.015)
            sky = blendSkyClouds(sky, cloudSamples(worldDir), worldDir.y, horizonFactor, sc);
        #elif CLOUD_STYLE == 1
        if (includeClouds) {
            vec4 cloud = computeClouds2D(worldDir, st, cloudLit, cloudDark, horizon, camPos, timeSec, !includeCelestial);
            sky = mix(sky, cloud.rgb, cloud.a);
        }
        #endif
        return sky;
    }
    #endif
    #ifdef HELIOS_CLOUD_PREFETCH
    vec2 cloudLayer = cloudSamples(vec3(worldDir.x, up, worldDir.z));
    #endif

    // Mie forward scattering around the sun.
    float sunCos = dot(worldDir, st.sunDir);
    float sunRise = smoothstep(-0.08, 0.06, st.sunHeight);
    float sunVis = horizonVis * sunRise * sunHaloFade;
    if (sunVis > 0.001 && sunCos > 0.0) {
        sky += solarGlow(saturate(sunCos), horizonFactor, st.sunsetAmt) * sunVis;
    }

    float moonCos = dot(worldDir, st.moonDir);
    float moonRise = 1.0 - sunRise;
    float moonVis = horizonVis * moonRise * (1.0 - st.rainAmt * 0.94) * (1.0 - storm);
    if (moonVis > 0.001 && moonCos > 0.0) sky += moonHaloLight(moonCos, moonVis);

    if (includeCelestial) {
        sky += computeStars(worldDir, st, timeSec);

        // HDR Sun Disc (blooms & tonemaps into warm white-gold core in AgX; hidden by full rain)
        float sunDiscVis = horizonVis * sunRise * discFade;
        if (sunCos > 0.9985 && sunDiscVis > 0.01 && worldDir.y > -0.04) {
            float sunDisc = smoothstep(0.9985, 0.99935, sunCos);
            vec3 sunDiscCol = mix(vec3(14.0, 11.2, 7.6), vec3(15.0, 6.2, 2.2), st.sunsetAmt);
            sky += sunDiscCol * sunDisc * sunDiscVis * smoothstep(-0.04, 0.02, worldDir.y);
        }

        float moonDiscVis = horizonVis * moonRise * discFade;
        if (moonCos > 0.9989 && moonDiscVis > 0.01 && worldDir.y > -0.04) {
            sky += moonDiscLight(worldDir, moonCos, moonDiscVis, smoothstep(-0.04, 0.02, worldDir.y));
        }
    }

    #ifdef HELIOS_CLOUD_PREFETCH
    if (includeClouds) sky = blendSkyClouds(sky, cloudLayer, worldDir.y, horizonFactor, saturate(sunCos));
    #elif CLOUD_STYLE == 1
    if (includeClouds) {
        vec4 clouds = computeClouds2D(worldDir, st, cloudLit, cloudDark, horizon, camPos, timeSec, !includeCelestial);
        sky = mix(sky, clouds.rgb, clouds.a);
    }
    #endif

    return max(sky, vec3(0.0));
}

// Atmospheric and border fog are both zero near the camera. Cutout
// vertices can use the same arithmetic on either side of that boundary.
vec4 airFogLayer(vec3 playerPos, float dist, vec3 worldDir, SkyTime st,
                 vec3 horizonCol, float farPlane, float eyeSkySmooth) {
    float eyeSky = smoothstep(0.02, 0.35, eyeSkySmooth);
    vec3 caveFog = vec3(0.004, 0.005, 0.008) * (CAVE_BRIGHTNESS / 0.08);
    vec3 outdoor = horizonCol;
    if (st.rainAmt < 0.87 && eyeSky > 0.001) {
        float sc = saturate(dot(worldDir, st.sunDir));
        float sunVis = smoothstep(-0.06, 0.10, st.sunHeight) * saturate(1.0 - st.rainAmt * 1.15);
        if (sunVis > 0.001 && sc > 0.0) {
            float s2 = sc * sc;
            float s4 = s2 * s2;
            float mie = s4 * sc * 0.24 + (s4 * s4 * s4) * 0.38 + s2 * st.sunsetAmt * 0.55;
            outdoor += mix(vec3(1.15, 0.82, 0.48), vec3(1.68, 0.80, 0.44), st.sunsetAmt) * mie * sunVis;
        }
    }
    vec3 fogCol = eyeSky > 0.001 ? mix(caveFog, outdoor, eyeSky) : caveFog;

    float fogAmt = 0.0;

    #ifdef ATMOSPHERIC_FOG
    // Zero-exp rational approximations: matches exp() fog cleanly without SFU stalls!
    float heightFactor = 1.0 / (1.0 + max(playerPos.y + 8.0, 0.0) * 0.018);
    float fogStart = 16.0;
    float density = (0.00145 + st.sunsetAmt * 0.0018) * FOG_DENSITY;
    float maxOutdoorFog = 0.64;
    if (st.rainAmt > 0.0) {
        float storm = saturate(thunderStrength) * st.rainAmt;
        fogStart = mix(16.0, 9.0, st.rainAmt * eyeSky);
        density += st.rainAmt * eyeSky * (0.0175 + storm * 0.0115) * FOG_DENSITY;
        maxOutdoorFog = mix(0.64, 0.86 + storm * 0.06, st.rainAmt);
    }
    float fogDist = max(dist - fogStart, 0.0);
    float fx = fogDist * density * mix(0.65, 1.30, heightFactor);
    float aerial = 1.0 - 1.0 / (1.0 + fx + 0.55 * fx * fx);
    fogAmt = max(fogAmt, aerial * mix(0.32, maxOutdoorFog, eyeSky));
    #endif

    #ifdef BORDER_FOG
    float border = smoothstep(farPlane * 0.70, farPlane * 0.98, dist);
    fogAmt = max(fogAmt, border);
    #endif

    return vec4(fogCol * fogAmt, 1.0 - fogAmt);
}

vec4 overworldFogLayer(
    vec3 playerPos,
    float dist,
    vec3 worldDir,
    SkyTime st,
    vec3 horizonCol,
    float farPlane,
    int eyeInWater,
    float eyeSkySmooth,
    float nightVis,
    float blindnessAmt,
    float darknessAmt
) {
    float darkEffect = max(blindnessAmt, darknessAmt);

    // Fast early-out for nearby outdoor/cave terrain: 16m in clear weather, 9m in rain mist!
    float nearSkip = (st.rainAmt > 0.0) ? mix(16.0, 9.0, st.rainAmt) : 16.0;
    // Keep ordinary air on one path, away from fluid and status branches.
    if (eyeInWater == 0 && darkEffect < 0.001) {
        if (dist <= nearSkip && dist < farPlane * 0.70) return vec4(0.0, 0.0, 0.0, 1.0);
        return airFogLayer(playerPos, dist, worldDir, st, horizonCol, farPlane, eyeSkySmooth);
    }

    if (eyeInWater == 1) {
        return submergedLayer(waterMedium(st, eyeSkySmooth, nightVis), dist, worldDir.y, darkEffect);
    }
    if (eyeInWater == 2) {
        float lavaFog = 1.0 - exp(-dist * 0.85);
        return vec4(vec3(1.1, 0.26, 0.04) * lavaFog, 1.0 - lavaFog);
    }
    if (eyeInWater == 3) {
        float snowFog = 1.0 - exp(-dist * 0.65);
        return vec4(vec3(0.65, 0.72, 0.82) * snowFog, 1.0 - snowFog);
    }

    vec4 result = airFogLayer(playerPos, dist, worldDir, st, horizonCol, farPlane, eyeSkySmooth);

    // Apply Blindness / Warden Darkness AFTER atmospheric fog so it can never be overwritten!
    if (darkEffect > 0.001) {
        float dFog = smoothstep(2.0, 12.0, dist) * darkEffect;
        result = mix(result, vec4(0.004, 0.004, 0.008, 0.0), saturate(dFog));
    }

    return result;
}

vec3 applyOverworldFog(
    vec3 color,
    vec3 playerPos,
    float dist,
    vec3 worldDir,
    SkyTime st,
    vec3 horizonCol,
    float farPlane,
    int eyeInWater,
    float eyeSkySmooth,
    float nightVis,
    float blindnessAmt,
    float darknessAmt
) {
    vec4 layer = overworldFogLayer(playerPos, dist, worldDir, st, horizonCol, farPlane,
                                  eyeInWater, eyeSkySmooth, nightVis, blindnessAmt, darknessAmt);
    return color * layer.a + layer.rgb;
}

// --- Nether Sky & Fog ---
vec3 computeNetherSky(vec3 worldDir, vec3 vanillaFogLinear) {
    float h = saturate(worldDir.y * 0.5 + 0.5);
    vec3 lowCol  = max(vanillaFogLinear * 1.15, vec3(0.18, 0.045, 0.02));
    vec3 highCol = max(vanillaFogLinear * 0.55, vec3(0.06, 0.018, 0.012));
    return mix(lowCol, highCol, h);
}

vec3 applyNetherFog(vec3 color, float dist, float farPlane, vec3 vanillaFogLinear, float blindnessAmt, float darknessAmt) {
    vec3 nFog = max(vanillaFogLinear * 1.05, vec3(0.14, 0.035, 0.018));
    float d = 1.0 - exp(-dist * 0.011 * FOG_DENSITY);
    float border = smoothstep(farPlane * 0.60, farPlane * 0.98, dist);
    vec3 result = mix(color, nFog, saturate(max(d * 0.85, border)));
    float darkEffect = max(blindnessAmt, darknessAmt);
    if (darkEffect > 0.001) {
        result = mix(result, vec3(0.004, 0.002, 0.002), saturate(smoothstep(2.0, 12.0, dist) * darkEffect));
    }
    return result;
}

// --- The End Sky & Fog (with MC 1.21.9+ / 26.4 endFlashIntensity & asymmetric stars) ---
vec3 computeEndSky(vec3 worldDir, float timeSec, float endFlash) {
    float up = abs(worldDir.y);
    float hemiSeed = step(0.0, worldDir.y) * 37.0;
    vec3 baseSpace = mix(vec3(0.032, 0.016, 0.065), vec3(0.007, 0.005, 0.018), smoothstep(0.0, 0.75, up));

    vec2 nebUV = worldDir.xz / (up + 0.45) * 1.6 + vec2(timeSec * 0.003 + hemiSeed * 0.1, -timeSec * 0.002);
    float neb = fbm3(nebUV);
    float band = exp(-abs(worldDir.y - 0.12 * sin(worldDir.x * 2.5)) * 4.5);
    vec3 nebCol = mix(vec3(0.14, 0.04, 0.24), vec3(0.04, 0.14, 0.22), fbm3(nebUV * 1.7 + 4.0));
    baseSpace += nebCol * smoothstep(0.40, 0.85, neb) * band * 0.55;

    vec2 sp = worldDir.xz / (up + 0.35) * 95.0 + vec2(hemiSeed, hemiSeed * 0.7);
    vec2 cell = floor(sp);
    float h = hash12(cell);
    if (h > 0.972) {
        float d = length(fract(sp) - 0.5);
        float s = (1.0 - smoothstep(0.02, 0.18, d)) * (0.65 + 0.35 * sin(timeSec * 2.0 + h * 50.0));
        baseSpace += vec3(0.85, 0.78, 1.0) * s * 1.4;
    }

    baseSpace += vec3(0.28, 0.12, 0.42) * endFlash;
    return baseSpace;
}

vec3 applyEndFog(vec3 color, float dist, float farPlane, float endFlash, float blindnessAmt, float darknessAmt) {
    vec3 eFog = vec3(0.028, 0.015, 0.055) + vec3(0.12, 0.05, 0.20) * endFlash;
    float d = 1.0 - exp(-dist * 0.0055 * FOG_DENSITY);
    float border = smoothstep(farPlane * 0.68, farPlane * 0.98, dist);
    vec3 result = mix(color, eFog, saturate(max(d * 0.75, border)));
    float darkEffect = max(blindnessAmt, darknessAmt);
    if (darkEffect > 0.001) {
        result = mix(result, vec3(0.004, 0.002, 0.008), saturate(smoothstep(2.0, 12.0, dist) * darkEffect));
    }
    return result;
}

#endif // HELIOS_SKY_GLSL
