extern number elapsed;
extern vec2 screen_dim;

vec2 warpLens(vec2 uv, float strength) {
    vec2 pos = uv * 2.0 - 1.0;
    pos *= 1.04;
    vec2 sq = pos * pos;
    pos.x *= 1.0 + sq.y * strength;
    pos.y *= 1.0 + sq.x * strength;
    return pos * 0.5 + 0.5;
}

vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords) {
    vec2 p = warpLens(tex_coords, 0.095);

    if (p.x < 0.0 || p.x > 1.0 || p.y < 0.0 || p.y > 1.0) {
        return vec4(0.0, 0.0, 0.0, 1.0);
    }

    float drift = sin(elapsed * 2.0) * 0.0022;
    float red   = Texel(tex, vec2(p.x - drift, p.y)).r;
    float green = Texel(tex, p).g;
    float blue  = Texel(tex, vec2(p.x + drift, p.y)).b;

    vec3 rgb = vec3(red, green, blue);

    float line_phase = p.y * screen_dim.y + elapsed * 28.0;
    rgb -= sin(line_phase) * 0.03;

    return vec4(rgb, 1.0) * color;
}
