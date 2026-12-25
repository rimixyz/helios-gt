// Helios GT - Quarter-resolution light pass
// Hoists sun UV, SkyTime, cave eyeSky mask, godray base color & decay once per quad!

#include "/lib/settings.glsl"
#include "/lib/common.glsl"
#include "/lib/sky.glsl"

uniform float rainStrength;
uniform ivec2 eyeBrightnessSmooth;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 shadowLightPosition;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjection;

out vec2 texCoord;
flat out vec2 vSunScreenUV;
flat out vec3 vRayBaseColor;
flat out float vRayDecay;

void main() {
    texCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;

    #if defined(DIM_OVERWORLD) && defined(GODRAYS)
        float eyeSky = smoothstep(0.02, 0.25, float(eyeBrightnessSmooth.y) / 240.0);
        SkyTime st = computeSkyTime(sunPosition, moonPosition, shadowLightPosition, gbufferModelViewInverse, rainStrength);
        vec3 sunViewDir = safeNormalize(sunPosition, vec3(0.0, 1.0, 0.0));
        float sunForwardDot = -sunViewDir.z;
        vec4 sunClip = gbufferProjection * vec4(sunPosition, 1.0);
        vSunScreenUV = (sunClip.xy / max(abs(sunClip.w), 1e-4)) * 0.5 + 0.5;

        float storm = saturate(thunderStrength) * st.rainAmt;
        float sunVis = smoothstep(0.0, 0.12, st.sunHeight) * (1.0 - st.rainAmt * 0.96) * (1.0 - storm);
        float facing = smoothstep(0.08, 0.55, sunForwardDot);
        vec3 rayColor = mix(vec3(1.45, 1.05, 0.62), vec3(2.15, 0.82, 0.30), st.sunsetAmt);
        // Multiplying by eyeSky eliminates 100% of daytime godray depth fetches inside caves!
        vRayBaseColor = rayColor * (facing * sunVis * eyeSky * GODRAYS_STRENGTH * 0.42);
        vRayDecay = pow(0.32, 1.0 / float(GODRAYS_SAMPLES));
    #else
        vSunScreenUV  = vec2(-10.0);
        vRayBaseColor = vec3(0.0);
        vRayDecay     = 1.0;
    #endif

    gl_Position = gl_ProjectionMatrix * (gl_ModelViewMatrix * gl_Vertex);
}
