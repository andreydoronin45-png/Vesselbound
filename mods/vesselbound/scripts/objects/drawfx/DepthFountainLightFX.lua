local DepthFountainLightFX, super = Class(FXBase)

function DepthFountainLightFX:init(priority)
    super.init(self, priority or 50)

    self.shader = love.graphics.newShader([[
        extern vec3 fountain_color;
        extern number tint_strength;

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
            vec3 fountain_tinted = mix(vec3(luminance), vec3(luminance) * fountain_color * 1.35, tint_strength);
            vec3 final_base = mix(pixel.rgb, fountain_tinted, 0.78);

            return vec4(final_base, pixel.a);
        }
    ]])
end

function DepthFountainLightFX:draw(texture)
    local fountain = Game.world and Game.world.map and Game.world.map:getEvent("depthfountain")
    if not fountain then
        Draw.draw(texture)
        return
    end

    local fc = fountain:getPaletteColor(fountain.shift)

    local prev_shader = love.graphics.getShader()
    love.graphics.setShader(self.shader)

    self.shader:send("fountain_color", { fc[1], fc[2], fc[3] })
    self.shader:send("tint_strength", 0.9)

    Draw.draw(texture)
    love.graphics.setShader(prev_shader)
end

return DepthFountainLightFX
