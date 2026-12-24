// Helios GT - Terrain Vertex Shader (Solid & Cutout)
// Hoists SkyTime & sky/sun colors to flat outs -> saves ~45 ALU ops/pixel on GT 710!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"

in vec4 mc_Entity;
in vec2 mc_midTexCoord;

uniform float frameTimeCounter;
uniform float rainStrength;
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
out vec3 worldNormal;
flat out int matId;

#ifdef HELIOS_VERTEX_LIGHT
out vec3 vAmbient;
out vec3 vSunFlux;
flat out vec3 vLightDir;
flat out vec3 vHorizonCol;
flat out vec3 vTime;
#elif defined(DIM_OVERWORLD)
flat out vec3 vSunDir;
flat out vec3 vLightDir;
flat out vec3 vDirectCol;
flat out vec3 vZenithCol;
flat out vec3 vHorizonCol;
flat out vec4 vSkyParams; // x=sunHeight, y=dayAmt, z=sunsetAmt, w=rainAmt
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
    worldNormal = gl_Normal;

    #ifdef DIM_OVERWORLD
        SkyTime st  = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        #ifdef HELIOS_VERTEX_LIGHT
        // Interpolate diffuse light across block faces, keeping shadow tests,
        // emissives, local lights and the texture atlas at full pixel detail.
        vLightDir = st.lightDir;
        vHorizonCol = getHorizonColor(st);
        vTime = vec3(st.dayAmt, st.sunsetAmt, st.sunHeight);
        float hemi = gl_Normal.y * 0.5 + 0.5;
        float side = 1.0 - (0.10 + st.dayAmt * 0.08) * abs(gl_Normal.x);
        vec3 bounce = mix(vec3(0.008, 0.011, 0.018) * NIGHT_BRIGHTNESS, vec3(0.15, 0.13, 0.10), st.dayAmt);
        vec3 skyLight = mix(getZenithColor(st), vHorizonCol, 0.45);
        float scale = mix(0.52, 0.38, st.dayAmt * SHADOW_STRENGTH);
        scale = mix(scale, 0.62, st.rainAmt * 0.8);
        float ao = mix(0.35, 1.0, saturate(vanillaAO));
        vAmbient = mix(bounce, skyLight, 0.25 + 0.75 * hemi) * (side * scale * sqr(lmCoord.y) * ao);
        float ndl = dot(gl_Normal, vLightDir);
        float diffuse = max(ndl, 0.0) * smoothstep(0.015, 0.11, ndl);
        #ifndef TERRAIN_SOLID
            if (matId == 10002 || matId == 10003 || matId == 10004 || matId == 10006 || matId == 10007)
                diffuse = saturate(ndl * 0.55 + 0.45);
        #endif
        float directAO = mix(0.65 - 0.40 * st.dayAmt, 1.0, ao);
        vSunFlux = (getSunLightColor(st) + getMoonLightColor(st)) *
            (diffuse * directAO * smoothstep(0.14, 0.63, lmCoord.y));
        #else
        vSunDir     = st.sunDir;
        vLightDir   = st.lightDir;
        vDirectCol  = getSunLightColor(st) + getMoonLightColor(st);
        vZenithCol  = getZenithColor(st);
        vHorizonCol = getHorizonColor(st);
        vSkyParams  = vec4(st.sunHeight, st.dayAmt, st.sunsetAmt, st.rainAmt);
        #endif
    #endif

    gl_Position = gl_ProjectionMatrix * viewPos;
}
