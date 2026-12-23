// Helios GT - Sky Textured Fragment Shader
// Preserves custom Skyboxify resource packs in Overworld; End sky renders cleanly in deferred.fsh.

#include "/lib/settings.glsl"
#include "/lib/common.glsl"

uniform sampler2D gtexture;

in vec2 texCoord;
in vec3 viewPos;
in vec4 vertColor;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 fragColor;

void main() {
    #ifdef DIM_END
        discard;
        fragColor = vec4(0.0);
    #else
        vec4 tex = texture(gtexture, texCoord) * vertColor;
        if (tex.a < 0.004) discard;
        fragColor = vec4(toLinear(tex.rgb), tex.a);
    #endif
}
