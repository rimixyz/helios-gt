#ifdef IRIS_FEATURE_CUSTOM_IMAGES
#extension GL_ARB_shader_image_load_store : enable
#endif
// Helios GT - Terrain Vertex Shader (Solid & Cutout)
// Hoists SkyTime & sky/sun colors to flat outs -> saves ~45 ALU ops/pixel on GT 710!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"
#include "/lib/lamps.glsl"
#include "/lib/lamp_grid.glsl"

#if defined(HELIOS_LAMP_FIELD) && !defined(HELIOS_VERTEX_LIGHT)
out vec3 vLampTint;
#endif

#if defined(DIM_OVERWORLD) && defined(ENABLE_SHADOWS)
#include "/lib/space.glsl"
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
out vec3 vShadowCoord;
#ifdef PIXELATED_SHADOWS
out vec2 vShadowGrid;
#endif

// Match the caster's warped triangle before interpolation. Warping an
// interpolated position instead makes the middle of a block shadow itself.
vec3 terrainShadowCoord(vec3 pos, vec3 normal) {
    mat3 view = mat3(shadowModelView);
    vec3 scale = vec3(shadowProjection[0][0], shadowProjection[1][1], shadowProjection[2][2]);
    vec3 clip = (view * pos + shadowModelView[3].xyz) * scale + shadowProjection[3].xyz;
    vec3 n = view * normal;
    if (n.z < 0.0) n = -n; // Backlit foliage needs the light-facing side.

    // The radial warp stretches texels more along the radius than across it.
    // Project the face normal onto that radius to bound the filter footprint.
    const float texel = 2.0 * shadowDistance / float(shadowMapResolution);
    float r = length(clip.xy);
    float warp = shadowWarpBase + shadowWarpSlope * r;
    float radial = dot(n.xy, clip.xy) / max(r, 1e-5);
    vec2 slope = n.xy + clip.xy * ((shadowWarpSlope / shadowWarpBase) * radial);
    // One bilinear comparison covers a texel diagonal. The rotated
    // two- and four-tap kernels also need room for their outer samples.
    #if SHADOW_QUALITY == 0
    const float radius = 1.65;
    #elif SHADOW_QUALITY == 1
    const float radius = 2.75;
    #else
    const float radius = 3.0;
    #endif
    float offset = texel * (radius * warp * length(slope) + 0.035);
    vec3 coord = distortShadowClip(clip + scale * n * offset) * 0.5 + 0.5;
    coord.z -= 0.000005; // Leave room for depth quantization.
    return coord;
}
#endif

#ifdef HELIOS_VERTEX_LIGHT
#include "/lib/lighting.glsl"
uniform float nightVision;
uniform float far;
uniform float blindness;
uniform float darknessFactor;
uniform ivec2 eyeBrightnessSmooth;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
#endif

#ifdef DIM_NETHER
#include "/lib/lighting.glsl"
uniform vec3 fogColor;
uniform float nightVision;
uniform float far;
uniform float blindness;
uniform float darknessFactor;
out vec3 vNetherLight;
out vec4 vNetherFog;
#ifdef FAST_TERRAIN
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
#endif
#endif

#ifdef DIM_END
#include "/lib/lighting.glsl"
#ifdef FAST_TERRAIN
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
#endif
uniform float nightVision;
uniform float endFlashIntensity;
out vec3 vEndLight;
#endif

in vec4 mc_Entity;
in vec2 mc_midTexCoord;

uniform int isEyeInWater;
uniform float frameTimeCounter;
uniform float rainStrength;
uniform float wetness;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;

out vec2 texCoord;
out vec2 lmCoord;
out vec3 tintColor;
out float vanillaAO;
out vec3 playerPos;
#ifdef HELIOS_VERTEX_LIGHT
flat out vec3 worldNormal;
#else
out vec3 worldNormal;
#endif
flat out int matId;

#ifdef HELIOS_VERTEX_LIGHT
out float vNight;
out vec3 vAmbient;
out vec3 vSunFlux;
flat out vec3 vLightDir;
flat out float vDay;
#ifdef HELIOS_VERTEX_FOG
out vec4 vFog;
#else
flat out vec3 vHorizonCol;
flat out vec2 vSunTime;
flat out float vFogStartSq;
#endif
#elif defined(DIM_OVERWORLD)
flat out vec3 vSunDir;
flat out vec3 vLightDir;
out vec3 vDirectCol;
flat out vec3 vZenithCol;
flat out vec3 vHorizonCol;
flat out vec4 vSkyParams; // x=sunHeight, y=dayAmt, z=sunsetAmt, w=rainAmt
#endif

#ifdef DIM_OVERWORLD
// The ripple only modulates direct light. Keep emissive blocks and torch
// colors independent of the moving sun pattern. No additional noise reads.
vec3 submergedSun(vec3 p, float sky, vec3 normal, SkyTime st) {
    vec3 tint = vec3(0.50, 0.87, 1.04) + heliosMarsh * vec3(0.33, 0.08, -0.41);
    #ifdef WATER_WAVES
    float access = max(normal.y, 0.0) * sky * st.dayAmt * (1.0 - st.rainAmt);
    access *= saturate(-p.y) * (1.0 - 0.65 * heliosMarsh);
    if (access > 0.015) {
        vec2 uv = p.xz + cameraPosition.xz - st.sunDir.xz * (p.y + cameraPosition.y);
        float t = frameTimeCounter;
        float a = sin(dot(uv, vec2(1.22, 0.65)) + t * 1.14);
        float b = sin(dot(uv, vec2(-0.72, 1.38)) - t * 0.87);
        float crest = saturate(1.0 - abs(a + b));
        tint *= 1.0 + (crest * crest - 0.25) * (0.63 * WATER_WAVE_STRENGTH) * access;
    }
    #endif
    return tint;
}
#endif

void main() {
    texCoord  = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmCoord   = decodeLightmapUV((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy);
    tintColor = gl_Color.rgb;
    vanillaAO = gl_Color.a;

    matId = int(mc_Entity.x + 0.5);

    #ifdef DIM_OVERWORLD
    // Apply the cooler meadow tint only to green biome colors. Neutral
    // faces, wood and torchlight retain their own palette.
    float green = saturate((tintColor.g - max(tintColor.r, tintColor.b)) * 5.0);
    tintColor *= vec3(1.0) + green * vec3(-0.155, -0.025, 0.17);
    #ifndef TERRAIN_SOLID
    // Darken plant roots without another texture sample or grass shadow draw.
    if (matId == 10003 || matId == 10004 || matId == 10006) {
        float top = float(gl_MultiTexCoord0.y < mc_midTexCoord.y);
        float height = (matId == 10003) ? top : 0.5 * (top + float(matId == 10006));
        vanillaAO *= mix(0.48, 1.0, height);
    }
    #endif
    #endif

    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    vec3 pPos    = mat3(gbufferModelViewInverse) * viewPos.xyz + gbufferModelViewInverse[3].xyz;

    #if defined(WAVING_FOLIAGE) && !defined(TERRAIN_SOLID)
    float waveWeight = 0.0;
    if (matId == 10002) {
        waveWeight = 0.60;
    } else if ((matId == 10003 || matId == 10004) && gl_MultiTexCoord0.y < mc_midTexCoord.y) {
        waveWeight = 1.00;
    } else if (matId == 10006) {
        waveWeight = (gl_MultiTexCoord0.y < mc_midTexCoord.y) ? 1.45 : 1.00;
    }
    if (waveWeight > 0.0) {
        vec3 wPos = pPos + cameraPosition;
        float t = frameTimeCounter * 2.2;
        float amp = 0.070 * waveWeight;
        pPos.x += sin(t + wPos.x * 0.7 + wPos.z * 0.5 + wPos.y * 0.4) * amp;
        pPos.z += cos(t * 0.85 + wPos.z * 0.8 + wPos.x * 0.4) * amp * 0.8;
        viewPos = gbufferModelView * vec4(pPos, 1.0);
    }
    #endif

    // Terrain chunks are axis-aligned (only translated): gl_Normal is already world-space!
    // Eliminates 2x mat3*vec3 + 2x inversesqrt on millions of jungle leaf vertices per frame!
    playerPos   = pPos;
    worldNormal = safeNormalize(gl_Normal, vec3(0.0, 1.0, 0.0));

    #ifdef DIM_OVERWORLD
        #ifdef ENABLE_SHADOWS
        vShadowCoord = terrainShadowCoord(pPos, worldNormal);
        #ifdef PIXELATED_SHADOWS
        // Use the two axes of the face. Keep the grid anchored to the world.
        vec3 grid = (pPos + fract(cameraPosition)) * 16.0;
        vec3 axis = abs(worldNormal);
        vShadowGrid = axis.y >= max(axis.x, axis.z) ? grid.xz
                    : axis.x > axis.z ? grid.yz : grid.xy;
        #endif
        #endif
        SkyTime st  = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        #ifdef HELIOS_VERTEX_LIGHT
        vLightDir = st.lightDir;
        vDay = st.dayAmt;
        float nightShift = (1.0 - vDay) * (1.0 - nightVision) * 0.32;
        vNight = vDay < 0.98 ? nightShift * saturate(lmCoord.y * 4.0)
                             * (1.0 - saturate(lmCoord.x * 2.2)) : 0.0;
        vec3 zenith;
        vec3 direct;
        #ifdef HELIOS_VERTEX_FOG
        vec3 vHorizonCol;
        #endif
        // Past twilight all color ramps have reached an endpoint.
        bool clearDay = st.sunHeight >= 0.27 && st.rainAmt == 0.0;
        bool clearNight = st.sunHeight <= -0.19 && st.rainAmt == 0.0;
        if (clearDay || clearNight) {
            zenith = clearDay ? DAY_ZENITH : NIGHT_ZENITH;
            vHorizonCol = clearDay ? DAY_HORIZON : NIGHT_HORIZON;
            direct = clearDay ? DAY_SUN : NIGHT_MOON;
        } else {
            zenith = getZenithColor(st);
            vHorizonCol = getHorizonColor(st);
            direct = getSunLightColor(st) + getMoonLightColor(st);
        }
        #ifdef HELIOS_VERTEX_FOG
        float len2 = dot(pPos, pPos);
        float inv = inversesqrt(max(len2, 1e-8));
        float distanceToEye = len2 * inv;
        float eyeLight = float(eyeBrightnessSmooth.y) / 240.0;
        // Choose the common path with draw-wide uniforms. A canopy can straddle
        // the 16-block fog boundary many times within a single batch.
        if (isEyeInWater == 0 && max(blindness, darknessFactor) < 0.001) {
            vFog = airFogLayer(pPos, distanceToEye, pPos * inv, st, vHorizonCol, far, eyeLight);
        } else {
            vFog = overworldFogLayer(pPos, distanceToEye, pPos * inv, st, vHorizonCol, far,
                                     isEyeInWater, eyeLight, nightVision, blindness, darknessFactor);
        }
        #else
        vSunTime = vec2(st.sunsetAmt, st.sunHeight);
        float fogNear = (st.rainAmt > 0.0) ? mix(16.0, 9.0, st.rainAmt) : 16.0;
        vFogStartSq = isEyeInWater != 0 || max(blindness, darknessFactor) > 0.001
                    ? -1.0 : min(fogNear * fogNear, 0.49 * far * far);
        #endif
        float ao = mix(0.35, 1.0, saturate(vanillaAO));
        float damp = 1.0;
        if (wetness > 0.01 && lmCoord.y > 0.75 && worldNormal.y > 0.55) {
            #ifndef TERRAIN_SOLID
            bool isFoliageMat = (matId >= 10002 && matId <= 10007 && matId != 10005);
            if (!isFoliageMat)
            #endif
            {
                float wetMask = wetness * smoothstep(0.75, 0.95, lmCoord.y) * smoothstep(0.55, 0.85, worldNormal.y);
                damp = mix(1.0, 0.82, wetMask);
            }
        }
        vAmbient = surfaceAmbient(worldNormal, lmCoord.y, zenith, vHorizonCol,
                                  st.dayAmt, st.rainAmt, nightVision) * (ao * damp);

        // Shade local lights once per vertex on Low / Medium. Their
        // contribution travels in the existing ambient interpolator.
        if (lmCoord.x > 0.0
            #ifdef HANDHELD_LIGHT
            || max(heldBlockLightValue, heldBlockLightValue2) > 0
            #endif
        ) {
            vec3 tint = fireTint;
            #ifdef HELIOS_LAMP_FIELD
            if (lmCoord.x > 0.05) tint = nearbyTint(pPos, cameraPosition);
            #endif
            vAmbient += localLighting(lmCoord.x, tint, pPos, worldNormal, heldBlockLightValue,
                                      heldBlockLightValue2, frameTimeCounter) * localLightScale(ao, lmCoord.y, st.dayAmt);
        }
        float ndl = dot(worldNormal, vLightDir);
        float diffuse = max(ndl, 0.0) * smoothstep(0.015, 0.11, ndl);
        #ifndef TERRAIN_SOLID
            bool foliage = (matId >= 10002 && matId <= 10007 && matId != 10005);
            if (foliage) diffuse = saturate(ndl * 0.55 + 0.45);
        #endif
        float directAO = mix(0.65 - 0.40 * st.dayAmt, 1.0, ao);
        if (isEyeInWater == 1) direct *= submergedSun(pPos, lmCoord.y, worldNormal, st);
        vSunFlux = direct *
            (diffuse * directAO * damp * smoothstep(0.14, 0.63, lmCoord.y));
        #ifdef TERRAIN_SOLID
        // Shadow strength is uniform. Fold its constant contribution into
        // ambient light, leaving one multiply-add per pixel on solid blocks.
        vAmbient += vSunFlux * (1.0 - SHADOW_STRENGTH);
        vSunFlux *= SHADOW_STRENGTH;
        if (isEyeInWater == 1) {
            vec4 medium = waterMedium(st, float(eyeBrightnessSmooth.y) / 240.0, nightVision);
            // Underwater the solid pass reuses the air horizon and sunset
            // channels for scatter and density, after computing illumination.
            vHorizonCol = medium.rgb;
            vSunTime.x = medium.a;
        }
        #endif
        #else
        #ifdef HELIOS_LAMP_FIELD
        vLampTint = lmCoord.x > 0.05 ? nearbyTint(pPos, cameraPosition) : fireTint;
        #endif
        vSunDir     = st.sunDir;
        vLightDir   = st.lightDir;
        vDirectCol  = getSunLightColor(st) + getMoonLightColor(st);
        if (isEyeInWater == 1) vDirectCol *= submergedSun(pPos, lmCoord.y, worldNormal, st);
        vZenithCol  = getZenithColor(st);
        vHorizonCol = getHorizonColor(st);
        vSkyParams  = vec4(st.sunHeight, st.dayAmt, st.sunsetAmt, st.rainAmt);
        #endif
    #endif

    #ifdef DIM_NETHER
    vec3 haze = netherHaze(fogColor);
    float dark = max(blindness, darknessFactor);
    vNetherFog = netherMist(pPos, cameraPosition.y, far, haze, isEyeInWater, dark);
    #ifdef ATMOSPHERIC_FOG
    if (isEyeInWater != 2)
        netherAsh(vNetherFog, cameraPosition + pPos, haze, lmCoord.x, frameTimeCounter, dark);
    #endif
    vNetherFog.rgb += netherScatter(haze, lmCoord.x, worldNormal) * vNetherFog.a;
    vNetherLight = netherIrradiance(worldNormal, vanillaAO, lmCoord.x, haze, nightVision);
    #ifdef FAST_TERRAIN
    vNetherLight += computeArtificialLight(lmCoord.x, pPos, worldNormal,
                                          heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
    #endif
    #endif

    #ifdef DIM_END
    // The directional and ambient terms are affine in AO on a block face.
    // Keep lamp emission masks in the fragment stage for every preset.
    vEndLight = endIrradiance(worldNormal, vanillaAO, nightVision, endFlashIntensity);
    #ifdef FAST_TERRAIN
    vEndLight += computeArtificialLight(lmCoord.x, pPos, worldNormal,
                                       heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
    #endif
    #endif
    gl_Position = gl_ProjectionMatrix * viewPos;
}
