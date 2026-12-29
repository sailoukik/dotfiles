#version 440
// Shifts each part of the wallpaper by its depth. Rebuild after editing:
//   /usr/lib/qt6/bin/qsb --qt6 -o living.frag.qsb living.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 shift; // how far the nearest layer moves
    vec2 crop;  // part of the image that fits the screen
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D depth;

void main() {
    vec2 uv = (qt_TexCoord0 - 0.5) * crop * 0.965 + 0.5;
    // Step back along the shift so near layers slide over far ones
    vec2 p = uv;
    for (int i = 0; i < 4; i++) p = uv + shift * (texture(depth, p).r - 0.35);
    fragColor = vec4(texture(source, p).rgb, 1.0) * qt_Opacity;
}
