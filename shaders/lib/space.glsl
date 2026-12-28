// ============================================================================
// Helios GT - Coordinate Space & Non-Linear Shadow Distortion Helpers
// ============================================================================

#ifndef HELIOS_SPACE_GLSL
#define HELIOS_SPACE_GLSL

// Preserve the near texel density of the 24-block projection when
// extending the fast profile. Both caster and receiver use this warp.
#ifdef HELIOS_VERTEX_LIGHT
    const float shadowFocus = max(0.75, 24.0 / shadowDistance);
#else
    const float shadowFocus = 1.0;
#endif

vec3 screenToView(vec3 screenPos, mat4 projInv) {
    vec4 ndc = vec4(screenPos * 2.0 - 1.0, 1.0);
    vec4 view = projInv * ndc;
    return view.xyz / view.w;
}

// Fast exact view-space Z from depth (2 MADs + 1 div instead of full mat4*vec4!)
float screenDepthToViewZ(float depth, mat4 projInv) {
    float ndcZ = depth * 2.0 - 1.0;
    return (projInv[2][2] * ndcZ + projInv[3][2]) / (projInv[2][3] * ndcZ + projInv[3][3]);
}

vec3 viewToScreen(vec3 viewPos, mat4 proj) {
    vec4 clip = proj * vec4(viewPos, 1.0);
    return (clip.xyz / clip.w) * 0.5 + 0.5;
}

vec3 viewToPlayer(vec3 viewPos, mat4 modelViewInv) {
    return (modelViewInv * vec4(viewPos, 1.0)).xyz;
}

vec3 viewDirToWorld(vec3 viewDir, mat4 modelViewInv) {
    return normalize(mat3(modelViewInv) * viewDir);
}

const float shadowWarpBase = 0.18 * shadowFocus;
const float shadowWarpSlope = 0.82;

float getShadowDistortFactor(vec2 shadowNdcXY) {
    float r = length(shadowNdcXY);
    // Extend the outer part only. The two lines meet at eight blocks
    // in the default 32-block projection and the rim still maps to 1.
    float inner = shadowWarpBase + shadowWarpSlope * r;
    float outer = 1.0 + (1.06 - 0.24 * shadowFocus) * (r - 1.0);
    return max(inner, outer);
}

vec3 distortShadowClip(vec3 shadowClip) {
    float factor = getShadowDistortFactor(shadowClip.xy);
    shadowClip.xy /= factor;
    shadowClip.z  *= 0.5; // prevents Z clipping on tall mountains
    return shadowClip;
}

#endif // HELIOS_SPACE_GLSL
