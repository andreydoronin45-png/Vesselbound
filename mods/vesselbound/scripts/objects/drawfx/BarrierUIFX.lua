local BarrierUIFX, super = Class(FXBase)

function BarrierUIFX:init(priority)
    super.init(self, priority or 100)

    self.shader = love.graphics.newShader([[
        extern vec3 barrier_light_color;
        extern number light_intensity;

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
            vec3 base_rgb = mix(grayscale_rgb, pixel.rgb, color_factor);

            vec3 lit_rgb = mix(base_rgb * 0.72, base_rgb, light_intensity) + (barrier_light_color * light_intensity * 0.18);

            return vec4(lit_rgb, pixel.a);
        }
    ]])
end

function BarrierUIFX:draw(texture)
    local barrier = Game.world and Game.world.map and Game.world.map:getEvent("utbarrier")

    local red, green, blue = 1, 1, 1
    local light_intensity = 0.0

    if barrier then
        local target = Game.world.player
        if target then
            red, green, blue = barrier:getLightAt(target.x, target.y - 20)
            light_intensity = (red + green + blue) / 3
        end
    end

    local prev_shader = love.graphics.getShader()
    love.graphics.setShader(self.shader)

    self.shader:send("barrier_light_color", { red, green, blue })
    self.shader:send("light_intensity", light_intensity)

    Draw.draw(texture)
    love.graphics.setShader(prev_shader)
end

return BarrierUIFX
