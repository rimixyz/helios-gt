#ifdef IRIS_FEATURE_CUSTOM_IMAGES
#extension GL_ARB_shader_image_load_store : enable
#endif
// Helios GT - Shadow Vertex Shader (Cutout blocks & optional waving foliage)

#include "/lib/settings.glsl"
#include "/lib/space.glsl"

in vec4 mc_Entity;
in vec2 mc_midTexCoord;

uniform float frameTimeCounter;
uniform vec3 cameraPosition;
uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;

#ifdef HELIOS_LAMP_FIELD
#define HELIOS_LAMP_WRITER
#include "/lib/lamp_grid.glsl"
#endif

out vec2 texCoord;
flat out int vSolidShadow;

void main() {
    texCoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vSolidShadow = 0;

    int matId = int(mc_Entity.x + 0.5);

    // Skip water (shadowTranslucent=false already skips it, double-safe!)
    if (matId == 10001) {
        gl_Position = vec4(-10.0, -10.0, -10.0, 1.0);
        return;
    }

    // Skip ground grass & flowers when GRASS_SHADOWS is off (huge GT 710 win!)
    #ifndef GRASS_SHADOWS
    if (matId == 10003 || matId == 10004 || matId == 10006 || matId == 10007) {
        gl_Position = vec4(-10.0, -10.0, -10.0, 1.0);
        return;
    }
    #endif

    // At 512px/GT710 shadow quality, solid leaf shadows eliminate millions of jungle atlas fetches & shimmer!
    #if SHADOW_QUALITY <= 1
        vSolidShadow = (matId == 10002) ? 1 : 0;
    #else
        vSolidShadow = 0;
    #endif

    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;

    #ifdef HELIOS_LAMP_FIELD
    if (matId >= 10010)
        registerLamp(matId, (shadowModelViewInverse * viewPos).xyz, cameraPosition);
    #endif

    #ifdef WAVING_FOLIAGE
    float waveWeight = 0.0;
    if (matId == 10002) {
        waveWeight = 0.60;
    } else if ((matId == 10003 || matId == 10004) && gl_MultiTexCoord0.y < mc_midTexCoord.y) {
        waveWeight = 1.00;
    } else if (matId == 10006) {
        waveWeight = (gl_MultiTexCoord0.y < mc_midTexCoord.y) ? 1.45 : 1.00;
    }
    if (waveWeight > 0.0) {
        vec3 playerPos = (shadowModelViewInverse * viewPos).xyz;
        vec3 worldPos  = playerPos + cameraPosition;
        float t = frameTimeCounter * 2.2;
        float amp = 0.070 * waveWeight;
        playerPos.x += sin(t + worldPos.x * 0.7 + worldPos.z * 0.5 + worldPos.y * 0.4) * amp;
        playerPos.z += cos(t * 0.85 + worldPos.z * 0.8 + worldPos.x * 0.4) * amp * 0.8;
        viewPos = shadowModelView * vec4(playerPos, 1.0);
    }
    #endif

    vec4 clipPos = gl_ProjectionMatrix * viewPos;
    // Iris orthographic shadow projection has w = 1.
    gl_Position = vec4(distortShadowClip(clipPos.xyz), 1.0);
}
