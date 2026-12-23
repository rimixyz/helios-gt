// ============================================================================
// Helios GT - Coordinate Space & Non-Linear Shadow Distortion Helpers
// ============================================================================

#ifndef HELIOS_SPACE_GLSL
#define HELIOS_SPACE_GLSL

const float SHADOW_DISTORT_FACTOR = 0.82;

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

// Non-linear radial distortion: gives 512px shadow map ~1500px effective detail near player
float getShadowDistortFactor(vec2 shadowNdcXY) {
    float dist = length(shadowNdcXY);
    return mix(1.0, dist, SHADOW_DISTORT_FACTOR);
}

vec3 distortShadowClip(vec3 shadowClip) {
    float factor = getShadowDistortFactor(shadowClip.xy);
    shadowClip.xy /= factor;
    shadowClip.z  *= 0.5; // prevents Z clipping on tall mountains
    return shadowClip;
}

#endif // HELIOS_SPACE_GLSL
