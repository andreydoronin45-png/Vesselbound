#pragma language glsl3

vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords)
{
    vec4 texColor = Texel(tex, texture_coords);

    // Check if the pixel is pure red (or very close)
    bool isPureRed =
        texColor.r > 0.99 &&
        texColor.g < 0.01 &&
        texColor.b < 0.01;

    if (isPureRed) {
        // Keep pure red pixels unchanged
        return texColor;
    }

    // Convert everything else to grayscale
    float gray = dot(texColor.rgb, vec3(0.299, 0.587, 0.114));
    return vec4(gray, gray, gray, texColor.a);
}