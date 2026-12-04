local BarrierLightFX, super = Class(FXBase)

function BarrierLightFX:init(priority)
    super.init(self, priority or 100)

    self.shader = love.graphics.newShader([[
        extern vec2 canvas_size;
        extern vec3 barrier_light_color;
        extern number light_intensity;
        extern number silhouette_darkness;

        vec4 effect(vec4 color, Image tex, vec2 tex_coord, vec2 screen_coord) {
            vec4 pixel = Texel(tex, tex_coord) * color;
            if (pixel.a <= 0.0) {
                return pixel;
            }

            bool is_red = pixel.r > 0.90 && pixel.g < 0.15 && pixel.b < 0.15;
            if (is_red) {
                return pixel;
            }

            float luminance = dot(pixel.rgb, vec3(0.299, 0.587, 0.114));
            vec3 grayscale_rgb = vec3(luminance);

            float color_factor = smoothstep(0.15, 0.85, light_intensity);
            vec3 tinted_base = mix(grayscale_rgb, pixel.rgb, color_factor);

            vec2 pixel_step = vec2(3.0 / canvas_size.x, 3.0 / canvas_size.y);
            float alpha_top   = Texel(tex, tex_coord + vec2(0.0, -pixel_step.y)).a;
            float alpha_left  = Texel(tex, tex_coord + vec2(-pixel_step.x, 0.0)).a;
            float alpha_right = Texel(tex, tex_coord + vec2(pixel_step.x, 0.0)).a;

            float rim_mask = 0.0;
            if (alpha_top < 0.5) rim_mask += 0.9;
            if (alpha_left < 0.5) rim_mask += 0.5;
            if (alpha_right < 0.5) rim_mask += 0.5;
            rim_mask = clamp(rim_mask, 0.0, 1.0);

            vec3 shaded_rgb = mix(tinted_base * (1.0 - silhouette_darkness), tinted_base, light_intensity);
            vec3 rim_glow = (barrier_light_color * rim_mask * light_intensity * 1.15) + (barrier_light_color * light_intensity * 0.25);

            return vec4(shaded_rgb + rim_glow, pixel.a);
        }
    ]])
end

function BarrierLightFX:draw(texture)
    local barrier = Game.world and Game.world.map and Game.world.map:getEvent("utbarrier")

    local red, green, blue = 1, 1, 1
    local light_intensity = 0.0

    if self.parent and barrier then
        local sample_x = self.parent.x
        local sample_y = self.parent.y - 20
        red, green, blue = barrier:getLightAt(sample_x, sample_y)
        light_intensity = (red + green + blue) / 3
    end

    local prev_shader = love.graphics.getShader()
    love.graphics.setShader(self.shader)

    self.shader:send("canvas_size", { texture:getWidth(), texture:getHeight() })
    self.shader:send("barrier_light_color", { red, green, blue })
    self.shader:send("light_intensity", light_intensity)
    self.shader:send("silhouette_darkness", 0.35)

    Draw.draw(texture)
    love.graphics.setShader(prev_shader)
end

return BarrierLightFX
