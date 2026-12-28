// A world-aligned 4-block lattice follows the camera in whole cells.
// Iris clears the 16^3 unsigned entries at the start of each frame.
#ifdef HELIOS_LAMP_FIELD
layout(r32ui) coherent uniform uimage3D heliosLights;

vec3 gridPosition(vec3 playerPos, vec3 camera) {
    return playerPos + mod(camera, 4.0) + 32.0;
}

#ifdef HELIOS_LAMP_WRITER
in vec4 at_midBlock;

// In the shadow pass the block center is identical for every face. Each
// corner keeps the closest source. Atomic max breaks equal-distance ties
// deterministically, even with multiple triangles writing the same cell.
void registerLamp(int id, vec3 position, vec3 camera) {
    if (id < 10010 || id > 10020 || id == 10012 || id == 10013) return;
    vec3 center = floor(gridPosition(position + at_midBlock.xyz / 64.0, camera)) + 0.5;
    if (any(lessThan(center, vec3(4.0))) || any(greaterThan(center, vec3(60.0)))) return;
    ivec3 base = ivec3(center * 0.25);
    uvec3 pos = uvec3(center);
    // Bits 0..3 store the light family, 4..21 store the block coordinates.
    // The top byte sorts by distance squared to the cell corner.
    uint key = (pos.z << 16u) | (pos.y << 10u) | (pos.x << 4u) | uint(id - 10009);
    // A block face has four consecutive vertices. Each updates a pair of
    // corners, so a full quad covers all eight without duplicate atomics.
    for (int i = gl_VertexID & 3; i < 8; i += 4) {
        ivec3 cell = base + (ivec3(i, i >> 1, i >> 2) & 1);
        vec3 delta = center - 4.0 * vec3(cell);
        uint priority = 192u - uint(4.0 * dot(delta, delta));
        imageAtomicMax(heliosLights, cell, (priority << 24u) | key);
    }
    memoryBarrier();
}
#else
// A single read per nearby lit vertex. This only tints existing light,
// so dark rooms cannot acquire light through a wall from the grid.
vec3 nearbyTint(vec3 playerPos, vec3 camera) {
    vec3 point = gridPosition(playerPos, camera);
    // Bias exact half-cell coordinates consistently despite camera rounding.
    if (any(lessThan(point, vec3(0.0))) || any(greaterThanEqual(point, vec3(61.99)))) return fireTint;
    uint key = imageLoad(heliosLights, ivec3(point * 0.25 + 0.5001)).r;
    if (key == 0u) return fireTint;
    vec3 center = vec3((uvec3(key) >> uvec3(4, 10, 16)) & 63u) + 0.5;
    vec3 delta = point - center;
    float weight = 1.0 - smoothstep(1.5, 15.0, dot(delta, delta));
    return mix(fireTint, lampTint(10009 + int(key & 15u)), weight);
}
#endif
#endif
