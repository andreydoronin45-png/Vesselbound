local BarrierLightFX, super = Class(FXBase)

function BarrierLightFX:init(priority)
    super.init(self, priority or 100)

    self.shader = love.graphics.newShader([[
        extern vec2 canvas_size;
        extern vec3 barrier_light_color;
        extern vec3 ahead_light_color;
        extern number light_intensity;
        extern number ahead_intensity;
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

            vec2 step_inner = vec2(1.5 / canvas_size.x, 1.5 / canvas_size.y);
            vec2 step_outer = vec2(3.5 / canvas_size.x, 3.5 / canvas_size.y);

            float top_in    = Texel(tex, tex_coord + vec2(0.0, -step_inner.y)).a;
            float left_in   = Texel(tex, tex_coord + vec2(-step_inner.x, 0.0)).a;
            float right_in  = Texel(tex, tex_coord + vec2(step_inner.x, 0.0)).a;

            float top_out   = Texel(tex, tex_coord + vec2(0.0, -step_outer.y)).a;
            float left_out  = Texel(tex, tex_coord + vec2(-step_outer.x, 0.0)).a;
            float right_out = Texel(tex, tex_coord + vec2(step_outer.x, 0.0)).a;

            float inner_rim = 0.0;
            if (top_in < 0.5)   inner_rim += 1.0;
            if (left_in < 0.5)  inner_rim += 0.6;
            if (right_in < 0.5) inner_rim += 0.6;
            inner_rim = clamp(inner_rim, 0.0, 1.0);

            float outer_rim = 0.0;
            if (top_out < 0.5)   outer_rim += 0.65;
            if (left_out < 0.5)  outer_rim += 0.35;
            if (right_out < 0.5) outer_rim += 0.35;
            outer_rim = clamp(outer_rim, 0.0, 1.0);

            float combined_rim = clamp(inner_rim * 0.75 + outer_rim * 0.45, 0.0, 1.0);

            float height_falloff = mix(1.15, 0.55, tex_coord.y);

            vec3 shaded_rgb = mix(tinted_base * (1.0 - silhouette_darkness), tinted_base, light_intensity);

            float shadow_factor = 1.0 - light_intensity;
            float backlight_power = shadow_factor * mix(0.45, 1.35, ahead_intensity);

            vec3 rim_color = max(ahead_light_color, vec3(0.82));
            vec3 rim_glow = (rim_color * combined_rim * backlight_power * height_falloff)
                          + (barrier_light_color * light_intensity * 0.22);

            return vec4(shaded_rgb + rim_glow, pixel.a);
        }
    ]])
end

function BarrierLightFX:draw(texture)
    local barrier = Game.world and Game.world.map and (Game.world.map:getEvent("utbarrier") or Game.world.map:getEvent("utbarrier3d"))

    local red, green, blue = 1, 1, 1
    local ahead_r, ahead_g, ahead_b = 1, 1, 1
    local light_intensity = 0.0
    local ahead_intensity = 0.0

    if self.parent and barrier then
        local sample_x = self.parent.x
        local sample_y = self.parent.y - 20
        red, green, blue, ahead_intensity, ahead_r, ahead_g, ahead_b = barrier:getLightAt(sample_x, sample_y)
        light_intensity = (red + green + blue) / 3
    end

    local tw, th = texture:getWidth(), texture:getHeight()

    if self.parent and barrier then
        local area_w = barrier.area_width or SCREEN_WIDTH
        local offset_from_center = (self.parent.x - area_w * 0.5) / (area_w * 0.5)
        local skew_x = offset_from_center * 0.35

        local shadow_factor = 1.0 - light_intensity
        local shadow_length = 0.25 + shadow_factor * 0.65
        local shadow_alpha = 0.16 + shadow_factor * 0.58

        local foot_y = th * 0.68
        pcall(function()
            local img_data = texture:newImageData()
            for y = th - 1, 0, -1 do
                local found = false
                for x = 0, tw - 1 do
                    local _, _, _, a = img_data:getPixel(x, y)
                    if a > 0.1 then
                        foot_y = y + 1
                        found = true
                        break
                    end
                end
                if found then break end
            end
            img_data:release()
        end)

        Draw.setColor(0, 0, 0, shadow_alpha)
        love.graphics.draw(
            texture,
            tw * 0.5,
            foot_y,
            0,
            1.0,
            -shadow_length,
            tw * 0.5,
            foot_y,
            skew_x,
            0
        )
        Draw.setColor(1, 1, 1, 1)
    end

    local prev_shader = love.graphics.getShader()
    love.graphics.setShader(self.shader)

    self.shader:send("canvas_size", { tw, th })
    self.shader:send("barrier_light_color", { red, green, blue })
    self.shader:send("ahead_light_color", { ahead_r or red, ahead_g or green, ahead_b or blue })
    self.shader:send("light_intensity", light_intensity)
    self.shader:send("ahead_intensity", ahead_intensity or light_intensity)
    self.shader:send("silhouette_darkness", 0.42)

    Draw.draw(texture)
    love.graphics.setShader(prev_shader)
end

return BarrierLightFX
