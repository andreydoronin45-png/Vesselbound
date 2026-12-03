vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords)
{
    vec4 pixel = Texel(texture, texture_coords);
    float brightness = max(pixel.r, max(pixel.g, pixel.b));
    float highlight = step(0.8, pixel.r) * step(0.7, pixel.b)
        * (1.0 - step(0.65, pixel.g));
    vec3 shadow = vec3(0.008, 0.008, 0.012) + brightness * vec3(0.065);
    vec3 orange = vec3(1.0, 0.18, 0.012);
    return vec4(mix(shadow, orange, highlight), pixel.a) * color;
}
