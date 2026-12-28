// Helios GT - Deferred Sky Pass Vertex Shader
// Hoists world ray, SkyTime, sky colors & cloud colors ONCE per fullscreen quad!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/space.glsl"

uniform float rainStrength;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjectionInverse;

uniform int isEyeInWater;
uniform float nightVision;
uniform ivec2 eyeBrightnessSmooth;
#if defined(HELIOS_SKY_FIRST) && defined(DIM_OVERWORLD)
uniform float frameTimeCounter;
uniform vec3 cameraPosition;
flat out vec3 vSunDisc;
flat out vec3 vHaloTint;
flat out vec3 vRimTint;
flat out vec3 vHaloScale;
#if CLOUD_STYLE == 1
flat out vec2 vCloudOrigin;
flat out vec4 vCloudRamp;
#endif
flat out float vUnderground;
#endif

#include "/lib/sky.glsl"

out vec2 texCoord;
out vec3 vWorldRay;
#ifdef DIM_NETHER
uniform vec3 fogColor;
flat out vec3 vNetherHaze;
#endif
#ifdef DIM_OVERWORLD
flat out vec3 vSunDir;
flat out vec3 vMoonDir;
flat out vec3 vLightDir;
flat out vec3 vZenithCol;
flat out vec3 vHorizonCol;
flat out vec3 vCloudLit;
flat out vec3 vCloudDark;
flat out vec4 vSkyParams; // x=sunHeight, y=dayAmt, z=sunsetAmt, w=rainAmt
#endif

#ifdef DIM_END
uniform vec3 endFlashPosition;
flat out vec3 vEndFlashDir;
#endif

void main() {
    #ifdef DIM_NETHER
    vNetherHaze = isEyeInWater == 2 ? netherLavaFog : netherHaze(fogColor);
    #endif
    #ifdef DIM_END
    vEndFlashDir = safeNormalize(mat3(gbufferModelViewInverse) * endFlashPosition, vec3(0.0));
    #endif
    texCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;

    // Far-plane projection inverse has constant w across quad -> exact linear world-ray interpolation!
    // Eliminates mat4*vec4 + 3 divides + mat3*vec3 on ~400k sky pixels/frame!
    vec3 farView = screenToView(vec3(texCoord, 1.0), gbufferProjectionInverse);
    vWorldRay = mat3(gbufferModelViewInverse) * farView;

    #ifdef DIM_OVERWORLD
        SkyTime st  = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        vSunDir     = st.sunDir;
        vMoonDir    = st.moonDir;
        vLightDir   = st.lightDir;
        vZenithCol  = getZenithColor(st);
        vHorizonCol = getHorizonColor(st);
        getCloudColors(st, vCloudLit, vCloudDark);
        #if defined(HELIOS_SKY_FIRST) && defined(DIM_OVERWORLD)
        float storm = saturate(thunderStrength) * st.rainAmt;
        float haloVis = saturate(1.0 - st.rainAmt * 1.15) * (1.0 - storm);
        float discVis = saturate(1.0 - st.rainAmt * 1.45);
        vec3 tint = mix(vec3(1.35, 0.92, 0.54), vec3(1.88, 0.86, 0.43), st.sunsetAmt);
        vSunDisc = mix(vec3(14.0, 11.2, 7.6), vec3(15.0, 6.2, 2.2), st.sunsetAmt) * discVis;
        vHaloTint = tint * haloVis;
        vRimTint = tint * (saturate(1.0 - st.rainAmt * 1.15) * st.dayAmt);
        vHaloScale = vec3(0.22, 0.92, 0.0) + vec3(0.20, 0.23, 0.95) * st.sunsetAmt;
        #if CLOUD_STYLE == 1 && defined(FAST_SKY)
        // Clear sky: denser noise is sunlit top. Rain sky: denser noise is dark storm belly.
        vec3 lowCol  = mix(vCloudDark, vCloudLit,  st.rainAmt);
        vec3 highCol = mix(vCloudLit,  vCloudDark, st.rainAmt);
        vec3 range   = highCol - lowCol;
        vCloudDark   = lowCol + range * 0.21;
        vCloudLit    = range;
        vCloudOrigin = cameraPosition.xz * 0.00072 + frameTimeCounter * vec2(0.00165, 0.00065);
        float clearEdge = 1.075 - CLOUD_COVERAGE;
        float clearTop  = 0.940 - CLOUD_COVERAGE * 0.36;
        float edge      = mix(clearEdge, mix(0.08, -0.05, storm), st.rainAmt);
        float top       = mix(clearTop,  mix(0.46,  0.32, storm), st.rainAmt);
        float maxAlpha  = mix(0.88, 0.98, st.rainAmt);
        float horScale  = mix(0.52, 0.72, st.rainAmt);
        vCloudRamp = vec4(edge, 1.0 / max(top - edge, 0.05), maxAlpha, horScale);
        #endif
        vUnderground = 1.0 - smoothstep(0.02, 0.35, float(eyeBrightnessSmooth.y) / 240.0);
        #endif
        // Haze replaces the horizon when the camera is submerged.
        if (isEyeInWater == 1)
            vHorizonCol = waterMedium(st, float(eyeBrightnessSmooth.y) / 240.0, nightVision).rgb;
        vSkyParams  = vec4(st.sunHeight, st.dayAmt, st.sunsetAmt, st.rainAmt);
    #endif

    gl_Position = gl_ProjectionMatrix * (gl_ModelViewMatrix * gl_Vertex);
}
