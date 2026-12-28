#ifdef IRIS_FEATURE_CUSTOM_IMAGES
#extension GL_ARB_shader_image_load_store : enable
#endif
// Helios GT - Shadow Solid Vertex Shader (Z-only NVIDIA fast path, zero texture fetch!)

#include "/lib/settings.glsl"
#include "/lib/space.glsl"

#ifdef HELIOS_LAMP_FIELD
in vec4 mc_Entity;
uniform vec3 cameraPosition;
uniform mat4 shadowModelViewInverse;
#define HELIOS_LAMP_WRITER
#include "/lib/lamp_grid.glsl"
#endif

void main() {
    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    #ifdef HELIOS_LAMP_FIELD
    int id = int(mc_Entity.x + 0.5);
    if (id >= 10010)
        registerLamp(id, (shadowModelViewInverse * viewPos).xyz, cameraPosition);
    #endif
    vec4 clipPos = gl_ProjectionMatrix * viewPos;
    gl_Position = vec4(distortShadowClip(clipPos.xyz), 1.0);
}
