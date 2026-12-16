extern number elapsed;
extern vec2 screen_dim;

vec4 effect(vec4 color, Image tex, vec2 tex_coords, vec2 screen_coords) {
    vec2 p = tex_coords;

    float drift = 0.0012;
    float red   = Texel(tex, vec2(clamp(p.x - drift, 0.0, 1.0), p.y)).r;
    float green = Texel(tex, p).g;
    float blue  = Texel(tex, vec2(clamp(p.x + drift, 0.0, 1.0), p.y)).b;

    vec3 rgb = vec3(red, green, blue);

    float scan_y = fract(elapsed * 0.8);
    float dist_above_px = mod(scan_y - p.y, 1.0) * screen_dim.y;

    float trail = smoothstep(35.0, 0.0, dist_above_px);
    rgb += vec3(0.08, 0.06, 0.06) * trail;

    float line_phase = p.y * screen_dim.y + elapsed * 28.0;
    rgb -= sin(line_phase) * 0.03;

    vec2 vig_uv = p * (1.0 - p.yx);
    float vig = pow(vig_uv.x * vig_uv.y * 16.0, 0.25);
    rgb *= clamp(vig, 0.35, 1.0);

    return vec4(rgb, 1.0) * color;
}
