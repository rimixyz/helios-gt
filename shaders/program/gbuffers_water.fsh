// Helios GT - Water & Translucent Blocks Fragment Shader
// Physically accurate blending, zero refraction ghosting, Snell's Window underwater,
// riverbed-anchored caustics, long-range half-res SSR & GGX golden sun sparkle!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/space.glsl"
#include "/lib/sky.glsl"
#ifdef DIM_END
#include "/lib/end_sky.glsl"
#endif

uniform sampler2D gtexture;
uniform sampler2D depthtex1;
#if defined(DIM_OVERWORLD) && (defined(WATER_SSR) || defined(WATER_REFRACTION))
uniform sampler2D colortex4;
#endif
uniform float alphaTestRef;
uniform float viewWidth;
uniform float viewHeight;
uniform float nightVision;
uniform float blindness;
uniform float darknessFactor;
uniform float frameTimeCounter;
uniform float far;
uniform int isEyeInWater;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;
uniform ivec2 eyeBrightnessSmooth;
uniform vec3 cameraPosition;
uniform vec3 fogColor;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;

#if defined(DIM_OVERWORLD) && defined(ENABLE_SHADOWS)
uniform sampler2DShadow shadowtex0;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
#endif

#ifdef DIM_END
uniform float endFlashIntensity;
flat in vec3 vEndFlashDir;
#endif

#if defined(HELIOS_LAMP_FIELD) && !defined(HELIOS_FAST_WATER)
#define HELIOS_SURFACE_TINT
in vec3 vLampTint;
#endif
#define HELIOS_USE_SHADOW_SAMPLER
#include "/lib/lighting.glsl"
#include "/lib/water.glsl"

#ifdef HELIOS_FAST_WATER
in vec3 vWaterLight;
flat in vec3 vWaterFill;
flat in vec3 vWaterTint;
#if defined(ENABLE_SHADOWS) && !defined(PIXELATED_SHADOWS)
in vec3 vWaterShadow;
#endif
#endif

in vec2 texCoord;
in vec2 lmCoord;
in vec4 vertColor;
in vec3 viewPos;
in vec3 playerPos;
in vec3 worldNormal;
flat in int matId;

#ifdef DIM_OVERWORLD
flat in vec3 vSunDir;
flat in vec3 vLightDir;
flat in vec3 vDirectCol;
flat in vec3 vZenithCol;
flat in vec3 vHorizonCol;
flat in vec3 vCloudLit;
flat in vec3 vCloudDark;
flat in vec4 vSkyParams;
#endif

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    vec3 wNorm = safeNormalize(worldNormal, vec3(0.0, 1.0, 0.0));
    float distSq   = dot(playerPos, playerPos);
    float invDist  = inversesqrt(max(distSq, 1e-8));
    float dist     = distSq * invDist;
    vec3  worldDir = playerPos * invDist;

    // --- Realistic Water (matId == 10001) ---
    if (matId == 10001) {
        #ifdef DIM_OVERWORLD
            // The underside never needs floor depth or screen-space reflections.
            float floorDepth = 1.0;
            if (isEyeInWater != 1)
                floorDepth = texelFetch(depthtex1, ivec2(gl_FragCoord.xy), 0).r;
            float waveBoost = 1.0 + vSkyParams.w * 0.42;
        #else
            float waveBoost = 1.0;
        #endif
        vec3 worldPos   = playerPos + cameraPosition;
        vec3 waterNormW = computeWaterNormalWorld(wNorm, worldPos, distSq, frameTimeCounter, waveBoost);
        vec3 waterNormV = safeNormalize(mat3(gbufferModelView) * waterNormW, vec3(0.0, 1.0, 0.0));

        #ifdef DIM_OVERWORLD
            SkyTime st;
            st.sunDir    = vSunDir;
            st.moonDir   = -vSunDir;
            st.lightDir  = vLightDir;
            st.sunHeight = vSkyParams.x;
            st.dayAmt    = vSkyParams.y;
            st.nightAmt  = 1.0 - smoothstep(-0.18, 0.06, st.sunHeight);
            st.sunsetAmt = vSkyParams.z;
            st.rainAmt   = vSkyParams.w;

            if (isEyeInWater == 1) {
                // A clearer window overhead and internal reflection toward the horizon.
                float mu = abs(dot(waterNormW, worldDir));
                float window = smoothstep(0.53, 0.75, mu);
                float trans = exp2(-dist * vertColor.a);
                float overhead = saturate(worldDir.y);
                float sky = smoothstep(0.08, 0.80, lmCoord.y);
                float sun = saturate(dot(worldDir, st.sunDir));
                float gleam = sqr(sqr(sqr(sqr(sun)))) * sky * st.dayAmt * (1.0 - st.rainAmt);
                #ifdef HELIOS_FAST_WATER
                vec3 lamp = vWaterLight;
                #else
                vec3 lamp = computeArtificialLight(lmCoord.x, playerPos, waterNormW, heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
                #endif
                vec3 haze = waterHaze(vertColor.rgb, worldDir.y);
                float rim = 0.58 + sky * (0.36 + overhead * 0.34);
                vec3 surface = vertColor.rgb * (rim + window * (1.25 + 2.5 * gleam));
                surface += lamp * (0.12 * (1.0 - 0.7 * window));
                vec3 color = mix(haze, surface, trans);
                float dark = max(blindness, darknessFactor);
                if (dark > 0.001) color = mix(color, vec3(0.004, 0.004, 0.008), dark);
                fragColor = vec4(color, mix(0.89, 0.24, window));
                return;
            }

            float shadowVis = 1.0;
            #ifdef ENABLE_SHADOWS
                #if defined(HELIOS_FAST_WATER) && !defined(PIXELATED_SHADOWS)
                shadowVis = distantSunVisibility(lmCoord.y);
                if (dist < shadowFadeEnd && lmCoord.y > 0.14)
                    shadowVis = filterShadowMap(shadowtex0, vWaterShadow, shadowFade(dist), gl_FragCoord.xy, lmCoord.y, true);
                #else
                shadowVis = sampleShadowMap(shadowtex0, playerPos, dist, wNorm, st.lightDir, gl_FragCoord.xy, lmCoord.y, true, true);
                #endif
            #else
                shadowVis = smoothstep(0.55, 0.94, lmCoord.y);
            #endif
            float effShadow = mix(1.0, shadowVis, SHADOW_STRENGTH) * smoothstep(0.14, 0.63, lmCoord.y);

            vec2 screenUV = gl_FragCoord.xy / vec2(viewWidth, viewHeight);
            bool hitsSky = (floorDepth >= 0.99995);

            // Both points lie on this pixel's camera ray. Reconstruct the floor
            // with one Z ratio and reuse it for the caustic projection.
            float floorZ = screenDepthToViewZ(floorDepth, gbufferProjectionInverse);
            #ifdef HELIOS_FAST_WATER
            float waterDepth = hitsSky ? 3.2 : max(abs(floorZ) * gl_FragCoord.w - 1.0, 0.0) * dist;
            #else
            float floorRatio = abs(floorZ) / max(abs(viewPos.z), 0.05);
            float waterDepth = hitsSky ? 3.2 : max((floorRatio - 1.0) * length(viewPos), 0.0);
            #endif
            vec3 shallowCol = vertColor.rgb;
            vec3 deepCol = shallowCol * vec3(0.38, 0.28, 0.37);
            float depthMix = 1.0 - exp(-waterDepth * vertColor.a);

            float waterSky   = smoothstep(0.05, 0.45, lmCoord.y);
            vec3 caveWaterAmb = vec3(0.012, 0.015, 0.022) * (CAVE_BRIGHTNESS / 0.08) + vec3(0.45, 0.50, 0.58) * nightVision;
            #ifdef HELIOS_FAST_WATER
            vec3 ambLight = vWaterFill * (lmCoord.y * lmCoord.y) + caveWaterAmb;
            vec3 artLight = vWaterLight;
            #else
            vec3 ambLight = mix(vZenithCol, vHorizonCol, 0.5) * 0.42 * (lmCoord.y * lmCoord.y) + caveWaterAmb;
            vec3 artLight = computeArtificialLight(lmCoord.x, playerPos, waterNormW, heldBlockLightValue, heldBlockLightValue2, frameTimeCounter);
            #endif

            // Gate direct sunlight term by waterSky so underground cave waterfalls don't glow daytime-blue!
            vec3 waterBody = mix(shallowCol, deepCol, depthMix) * (ambLight + vDirectCol * (0.28 * waterSky + 0.42 * effShadow) + artLight * (0.85 * localLightScale(1.0, lmCoord.y, st.dayAmt)));

            // Anchored riverbed caustics (projected along sun angle & masked off vertical submerged walls!)
            // Derivatives computed outside dynamic depth branch for clean 2x2 quad differentials!
            #ifdef WATER_CAUSTICS
            vec3 floorOffset = mat3(gbufferModelViewInverse) * (viewPos * floorRatio);
            vec3 floorNorm = safeNormalize(cross(dFdx(floorOffset), dFdy(floorOffset)), vec3(0.0, 1.0, 0.0));
            if (!hitsSky && isEyeInWater == 0 && effShadow > 0.01 && waterDepth > 0.12 && waterDepth < 9.0) {
                float horizFloor = smoothstep(0.45, 0.85, abs(floorNorm.y));
                if (horizFloor > 0.01) {
                    vec3 floorWorldPos = floorOffset + gbufferModelViewInverse[3].xyz + cameraPosition;
                    vec2 projXZ = floorWorldPos.xz - floorWorldPos.y * (st.lightDir.xz / max(st.lightDir.y, 0.35));
                    float caust = computeWaterCaustics(projXZ + waterNormW.xz * 0.25, frameTimeCounter);
                    float cFade = smoothstep(0.12, 0.65, waterDepth) * (1.0 - smoothstep(3.5, 9.0, waterDepth));
                    waterBody += vDirectCol * caust * cFade * horizFloor * effShadow * 0.11;
                }
            }
            #endif

            float skyVis = smoothstep(0.08, 0.82, lmCoord.y);
            float NdotV  = max(dot(waterNormW, -worldDir), 0.02);
            float fresnel = saturate(fresnelSchlick(NdotV, 0.032));

            // Compute SSR FIRST using Iris-legal colortex4 (gaux1) with smooth distance & steep-angle fade!
            vec4 ssr = vec4(0.0);
            #ifdef WATER_SSR
            if (isEyeInWater == 0 && fresnel > 0.065 && dist < 84.0 && (skyVis > 0.01 || lmCoord.x > 0.1)) {
                ssr = traceWaterSSR(colortex4, depthtex1, viewPos, waterNormV, gbufferProjection, gbufferProjectionInverse, gl_FragCoord.xy, vec3(screenUV, gl_FragCoord.z));
                ssr.a *= smoothstep(0.065, 0.14, fresnel) * (1.0 - smoothstep(64.0, 84.0, dist));
            }
            #endif

            vec3 reflCol;
            vec3 caveRefl = ambLight + artLight * 0.45;
            if (ssr.a > 0.96) {
                reflCol = ssr.rgb;
            } else if (skyVis < 0.05) {
                reflCol = mix(caveRefl, ssr.rgb, ssr.a * 0.92);
            } else {
                vec3 reflDirW = reflect(worldDir, waterNormW);
                #ifdef HELIOS_FAST_WATER
                // A normalized reflection stays unit length. Project the
                // broad cloud field only where Fresnel makes it visible.
                float up = saturate(reflDirW.y);
                vec3 skyRefl = mix(vZenithCol, vHorizonCol, pow3(1.0 - up));
                float sc = saturate(dot(reflDirW, vSunDir));
                float s4 = sqr(sqr(sc));
                skyRefl += (0.13 * s4 + 0.47 * sqr(sqr(s4))) * vWaterTint * st.dayAmt;
                #if CLOUD_STYLE == 1
                if (fresnel > 0.10 && st.dayAmt > 0.01) {
                    vec2 p = cloudPlane(reflDirW, cameraPosition, frameTimeCounter);
                    float shape = filteredNoise(p);
                    float density = cloudDensity(shape * 0.68 + 0.16, st.rainAmt);
                    vec3 cloud = mix(vCloudDark, vCloudLit, 0.43 + shape * 0.44);
                    float weight = smoothstep(0.10, 0.24, fresnel) * smoothstep(0.015, 0.21, up);
                    skyRefl = mix(skyRefl, cloud, density * weight * (0.76 + st.rainAmt * 0.16) * st.dayAmt);
                }
                #endif
                #else
                vec3 skyDir = safeNormalize(vec3(reflDirW.x, max(reflDirW.y, 0.015), reflDirW.z), vec3(0.0, 1.0, 0.0));
                bool needClouds = (fresnel * (1.0 - ssr.a) > 0.12) && (st.nightAmt < 0.85);
                vec3 skyRefl = computeOverworldSky(skyDir, st, vZenithCol, vHorizonCol, vCloudLit, vCloudDark, cameraPosition, frameTimeCounter, false, needClouds);
                #endif
                reflCol = mix(caveRefl, skyRefl, skyVis);
                reflCol = mix(reflCol, ssr.rgb, ssr.a * 0.92);
            }

            // Only scale the reflected scene above water. Keep underwater
            // total internal reflection and the sun glint independent.
            if (WATER_REFLECTION != 1.00 && isEyeInWater == 0)
                fresnel = saturate(fresnel * WATER_REFLECTION);

            // GGX Golden Sun / Moon Specular Sparkle (richer sunset gold shimmer!)
            float spec = ggxSunSpecular(waterNormW, -worldDir, st.lightDir, 0.052);
            #ifdef HELIOS_FAST_WATER
            vec3 sunSparkle = vWaterTint * (spec * effShadow * skyVis * 0.90);
            #else
            vec3 specCol = mix(vDirectCol, vDirectCol * vec3(1.08, 0.98, 0.90), st.sunsetAmt);
            vec3 sunSparkle = specCol * spec * effShadow * skyVis * (0.90 * (1.0 - st.rainAmt * 0.92));
            #endif

            float shoreSoft = (isEyeInWater == 0) ? smoothstep(0.0, 0.14, waterDepth) : 1.0;
            float bodyOpacity = saturate(mix(0.10, 0.86, depthMix)) * shoreSoft;

            vec3 finalWater;
            float outAlpha;

            #ifdef WATER_REFRACTION
            // Ghost-free refraction for deeper water; shallow riverbed stays 100% crisp full-res!
            if (isEyeInWater == 0 && !hitsSky && waterDepth > 0.65) {
                float refrStrength = smoothstep(0.65, 1.85, waterDepth);
                vec2 refrOff = waterNormV.xy * (0.014 * WATER_WAVE_STRENGTH * refrStrength);
                vec2 refrUV  = clamp(screenUV + refrOff, vec2(0.002), vec2(0.998));
                float refrD  = texture(depthtex1, refrUV).r;
                if (refrD <= gl_FragCoord.z || refrD >= 0.99995) refrUV = screenUV;

                vec3 refrScene = sanitizeHDR(texture(colortex4, refrUV).rgb);
                vec3 transmittance = exp(-waterDepth * vec3(0.42, 0.15, 0.075) / WATER_CLARITY);
                vec3 refrBody = mix(waterBody, refrScene * transmittance + waterBody * 0.40, 1.0 - bodyOpacity);

                // Full replacement where refrStrength == 1 -> ZERO double-image ghosting!
                vec3 fullWater = mix(refrBody, reflCol, fresnel) + sunSparkle;

                // Interpolate in premultiplied space before unpremultiplying by outAlpha -> zero bright transition ring!
                float blendAlpha = saturate(1.0 - (1.0 - bodyOpacity) * (1.0 - fresnel * shoreSoft));
                vec3 blendPremul = waterBody * bodyOpacity * (1.0 - fresnel) + reflCol * fresnel * shoreSoft + sunSparkle * shoreSoft;
                vec3 fullPremul  = fullWater * shoreSoft;

                outAlpha   = mix(blendAlpha, shoreSoft, refrStrength);
                finalWater = mix(blendPremul, fullPremul, refrStrength) / max(outAlpha, 0.04);
            } else {
                outAlpha = saturate(1.0 - (1.0 - bodyOpacity) * (1.0 - fresnel * shoreSoft));
                finalWater = (waterBody * bodyOpacity * (1.0 - fresnel) + reflCol * fresnel * shoreSoft + sunSparkle * shoreSoft) / max(outAlpha, 0.04);
            }
            #else
                outAlpha = saturate(1.0 - (1.0 - bodyOpacity) * (1.0 - fresnel * shoreSoft));
                finalWater = (waterBody * bodyOpacity * (1.0 - fresnel) + reflCol * fresnel * shoreSoft + sunSparkle * shoreSoft) / max(outAlpha, 0.04);
            #endif

            float eyeSky = float(eyeBrightnessSmooth.y) / 240.0;
            // Even full rain starts at nine blocks. Respect the border on short views.
            if (isEyeInWater != 0 || max(blindness, darknessFactor) >= 0.001 ||
                dist > 9.0 || dist >= far * 0.70)
                finalWater = applyOverworldFog(finalWater, playerPos, dist, worldDir, st, vHorizonCol, far, isEyeInWater, eyeSky, nightVision, blindness, darknessFactor);
            fragColor = vec4(sanitizeHDR(finalWater), outAlpha);
            return;
        #elif defined(DIM_NETHER)
            vec3 nCol = toLinear(vertColor.rgb) * vec3(0.25, 0.12, 0.10);
            vec4 mist = netherMist(playerPos, cameraPosition.y, far, netherHaze(fogColor), isEyeInWater, max(blindness, darknessFactor));
            nCol = nCol * mist.a + mist.rgb;
            fragColor = vec4(sanitizeHDR(nCol), 0.65);
            return;
        #else
            vec3 eCol = vec3(0.009, 0.013, 0.035) + computeEndSky(reflect(worldDir, waterNormW), frameTimeCounter, endFlashIntensity, vEndFlashDir) * 0.78;
            eCol = applyEndFog(eCol, dist, far, endFlashIntensity, blindness, darknessFactor);
            fragColor = vec4(sanitizeHDR(eCol), 0.72);
            return;
        #endif
    }

    // --- Ice, Stained Glass & Other Translucent Blocks ---
    vec4 tex = texture(gtexture, texCoord);
    if (tex.a < max(alphaTestRef, 0.004)) discard;
    vec3 albedoLinear = toLinear(tex.rgb * vertColor.rgb);

    #ifdef DIM_OVERWORLD
        SkyTime st;
        st.sunDir    = vSunDir;
        st.moonDir   = -vSunDir;
        st.lightDir  = vLightDir;
        st.sunHeight = vSkyParams.x;
        st.dayAmt    = vSkyParams.y;
        st.nightAmt  = 1.0 - smoothstep(-0.18, 0.06, st.sunHeight);
        st.sunsetAmt = vSkyParams.z;
        st.rainAmt   = vSkyParams.w;

        float shadowVis = 1.0;
        #ifdef ENABLE_SHADOWS
            shadowVis = sampleShadowMap(shadowtex0, playerPos, dist, wNorm, st.lightDir, gl_FragCoord.xy, lmCoord.y, false, false);
        #else
            shadowVis = smoothstep(0.55, 0.94, lmCoord.y);
        #endif

        // Preserve vanilla AO stored in vertColor.a (separateAo=true)!
        vec3 lit = shadeOverworldSurface(
            albedoLinear, wNorm, playerPos, worldDir, lmCoord, vertColor.a,
            shadowVis, matId, st.lightDir, vDirectCol, vZenithCol, vHorizonCol,
            st.dayAmt, st.rainAmt, heldBlockLightValue, heldBlockLightValue2,
            0.0, nightVision, frameTimeCounter
        );

        float alphaOut = tex.a;
        if (matId == 10005) {
            float NdotV = max(dot(wNorm, -worldDir), 0.02);
            float f = fresnelSchlick(NdotV, 0.05) * 0.55;
            vec3 reflDir = safeNormalize(reflect(worldDir, wNorm), vec3(0.0, 1.0, 0.0));
            vec3 skyRefl = computeOverworldSky(reflDir, st, vZenithCol, vHorizonCol, vCloudLit, vCloudDark, cameraPosition, frameTimeCounter, false, false);
            float spec = ggxSunSpecular(wNorm, -worldDir, st.lightDir, 0.08) * shadowVis * smoothstep(0.1, 0.6, lmCoord.y);
            lit = mix(lit, skyRefl, f * smoothstep(0.1, 0.7, lmCoord.y)) + vDirectCol * spec * 0.45;
            alphaOut = saturate(alphaOut + f * 0.35);
        }

        float eyeSky = float(eyeBrightnessSmooth.y) / 240.0;
        lit = applyOverworldFog(lit, playerPos, dist, worldDir, st, vHorizonCol, far, isEyeInWater, eyeSky, nightVision, blindness, darknessFactor);
        fragColor = vec4(sanitizeHDR(lit), alphaOut);
    #elif defined(DIM_NETHER)
        vec3 haze = netherHaze(fogColor);
        vec3 lit = shadeNetherSurface(albedoLinear, wNorm, playerPos, lmCoord, vertColor.a,
                                     matId, haze, heldBlockLightValue, heldBlockLightValue2,
                                     nightVision, frameTimeCounter);
        vec4 mist = netherMist(playerPos, cameraPosition.y, far, haze, isEyeInWater, max(blindness, darknessFactor));
        lit = lit * mist.a + mist.rgb;
        fragColor = vec4(sanitizeHDR(lit), tex.a);
    #else
        vec3 lit = shadeEndSurface(albedoLinear, wNorm, playerPos, lmCoord, vertColor.a, matId, heldBlockLightValue, heldBlockLightValue2, nightVision, endFlashIntensity, frameTimeCounter);
        lit = applyEndFog(lit, dist, far, endFlashIntensity, blindness, darknessFactor);
        fragColor = vec4(sanitizeHDR(lit), tex.a);
    #endif
}
