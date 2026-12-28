// Helios GT - The End. The sky and its water reflection use the same
// world directions. A single upper cap crosses the horizon without a seam.
#ifndef HELIOS_END_SKY_GLSL
#define HELIOS_END_SKY_GLSL

const float END_TEXEL = 1.0 / float(noiseTextureResolution);

vec3 endStars(vec2 cap, float height, float timeSec) {
    vec2 pos = cap * 144.0;
    vec3 seed = texelFetch(noisetex, ivec2(floor(pos)) & ivec2(noiseTextureResolution - 1), 0).rgb;
    if (seed.x < 0.925) return vec3(0.0);
    // Keep the entire kernel inside its cell, including below the horizon.
    vec2 offset = (fract(pos) - 0.5 + (seed.yz - 0.5) * 0.44) * max(height + 1.0, 1.0);
    float peak = (seed.x - 0.925) * 13.33333;
    float core = saturate(1.0 - dot(offset, offset) * (25.0 - 12.0 * peak));
    float spark = core * core * (0.022 + 0.95 * pow5(peak));
    float twinkle = 0.86 + 0.14 * sin(timeSec * 1.5707963 + 36.0 * seed.z);
    return mix(vec3(0.46, 0.67, 1.0), vec3(1.0, 0.75, 0.84), seed.y) *
           (spark * twinkle * STARS_STRENGTH);
}

vec3 computeEndSky(vec3 dir, float timeSec, float endFlash, vec3 flashDir) {
    float y = dir.y;
    float rim = saturate(1.0 - abs(y) * 2.55);
    vec3 sky = mix(vec3(0.0020, 0.0013, 0.0075), END_HORIZON, rim * rim);
    // The two star fields meet at zero intensity below the horizon.
    // The void does not pay for dust, the eclipse or the sky flash.
    if (y <= -0.30) {
        if (STARS_STRENGTH > 0.0)
            sky += endStars(dir.xz / (1.0 - y) + 0.71, -y, timeSec) * (saturate(-y - 0.30) * 0.22);
        return sky;
    }
    vec2 cap = dir.xz / (1.0 + y);
    float fade = smoothstep(-0.30, 0.05, y);

    // Tilted belt of violet dust. The coarse field warps the edges
    // and separates a brighter strand from a dark central lane.
    float lat = dot(dir, vec3(-0.42, 0.89, 0.165)) - 0.235;
    // The strand falls to zero before this bound, even at maximum warp.
    if (abs(lat) < 0.45) {
        vec2 p = cap * 5.45 + vec2(0.34 * sin(timeSec * 0.017453293), 0.0);
        vec3 low = textureLod(noisetex, p * END_TEXEL, 0.0).rgb;
        vec3 mid = textureLod(noisetex, p * (4.8 * END_TEXEL), 0.0).rgb;
        vec3 grain = textureLod(noisetex, p * (29.5 * END_TEXEL), 0.0).rgb;
        float dust = dot(vec3(low.g, mid.g, grain.r), vec3(0.42, 0.34, 0.24));
        float warp = (low.r - 0.5) * 0.26 + (mid.r - 0.5) * 0.073 + (grain.r - 0.5) * 0.017;
        float axis = lat + warp + (grain.g - 0.5) * 0.032;
        float body = sqr(saturate(1.0 - abs(axis) * 3.9));
        float wisp = sqr(saturate(1.0 - abs(axis - 0.055) * 16.0));
        float lane = 1.0 - (0.15 + 0.77 * mid.b) * sqr(saturate(1.0 - abs(axis + 0.035) * 12.0));
        vec3 hue = mix(vec3(0.148, 0.033, 0.210), vec3(0.019, 0.088, 0.214), low.b);
        float fleck = sqr(saturate((grain.b - 0.73) * 3.7));
        float detail = sqr(dust * 1.57) * (0.90 + fleck * 1.75);
        sky += hue * (fade * lane * (body + 0.52 * wisp) * detail);
    }
    if (STARS_STRENGTH > 0.0) sky += endStars(cap, y, timeSec) * fade;

    // Iris reports the flash in view space. Restrict the pulse to one
    // patch of sky even at peak intensity. No screen-wide exposure change.
    if (endFlash > 0.0) {
        float contact = saturate((dot(dir, flashDir) - 0.81) * (1.0 / 0.19));
        float pulse = sqr(sqr(contact)) * saturate(endFlash);
        sky += (sky + vec3(0.083, 0.041, 0.145)) * (pulse * fade);
    }

    // A dark occluder and a narrow asymmetric corona.
    float facing = dot(dir, END_ORB);
    if (facing > 0.90) {
        float radius = sqrt(max(2.0 - 2.0 * facing, 0.0));
        float edge = radius - 0.124;
        float light = saturate(0.46 + dot(dir - END_ORB, vec3(-2.8, 3.3, 0.0)));
        float halo = exp2(-abs(edge) * 33.0);
        vec3 disk = vec3(0.0015, 0.0009, 0.004) + vec3(0.008, 0.004, 0.02) * halo;
        sky += vec3(0.095, 0.033, 0.184) * (halo * (0.48 + light));
        sky = mix(disk, sky, smoothstep(-0.0016, 0.0016, edge));
        float arc = exp2(-abs(edge) * 480.0);
        sky += vec3(1.36, 1.01, 1.82) * arc * (0.06 + sqr(light));
    }
    return sky;
}

#endif
