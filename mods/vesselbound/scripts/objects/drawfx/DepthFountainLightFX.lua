local DepthFountainLightFX, super = Class(FXBase)

function DepthFountainLightFX:init(priority, color)
    super.init(self, priority or 50)
    self.fallback_color = color or { 0x00 / 255, 0xC5 / 255, 0xFF / 255 }

    self.rim_shader = love.graphics.newShader([[
        extern vec3 fountain_color;
        vec4 effect(vec4 color, Image tex, vec2 tex_coord, vec2 screen_coord) {
            vec4 pixel = Texel(tex, tex_coord) * color;
            if (pixel.a <= 0.0) {
                return pixel;
            }
            return vec4(fountain_color, pixel.a);
        }
    ]])

    self.dark_shader = love.graphics.newShader([[
        extern vec3 fountain_color;
        extern number darkness;

        vec4 effect(vec4 color, Image tex, vec2 tex_coord, vec2 screen_coord) {
            vec4 pixel = Texel(tex, tex_coord) * color;
            if (pixel.a <= 0.0) {
                return pixel;
            }

            bool is_red = pixel.r > 0.90 && pixel.g < 0.15 && pixel.b < 0.15;
            if (is_red) {
                return pixel;
            }

            vec3 darkened = pixel.rgb * (1.0 - darkness) + (fountain_color * 0.08);
            return vec4(darkened, pixel.a);
        }
    ]])
end

function DepthFountainLightFX:draw(texture)
    local fountain = nil
    if Game.battle and Game.battle.encounter and Game.battle.encounter.fountain then
        fountain = Game.battle.encounter.fountain
    elseif Game.world and Game.world.map then
        fountain = Game.world.map:getEvent("depthfountain")
    end

    local fc
    if fountain and fountain.getPaletteColor then
        fc = fountain:getPaletteColor(fountain.shift)
    elseif fountain and fountain.cur_color then
        fc = fountain.cur_color
    elseif Game.battle then
        fc = self.fallback_color
    else
        Draw.draw(texture)
        return
    end

    local prev_shader = love.graphics.getShader()

    if not Game.battle and not (self.parent and self.parent.no_shadow) then
        local ox, oy, ow, oh = self:getObjectBounds()
        Draw.setColor(0, 0, 0, 0.80)
        Draw.draw(texture, ox, oy + oh, 0, 1, -1, ox, oy + oh)
        Draw.setColor(1, 1, 1, 1)
    end

    local sy = (self.parent and select(2, self.parent:getFullScale())) or 2
    love.graphics.setShader(self.rim_shader)
    self.rim_shader:send("fountain_color", { fc[1], fc[2], fc[3] })
    Draw.setColor(1, 1, 1, 1)
    Draw.draw(texture, 0, -sy)

    love.graphics.setShader(self.dark_shader)
    self.dark_shader:send("fountain_color", { fc[1], fc[2], fc[3] })
    self.dark_shader:send("darkness", 0.82)
    Draw.draw(texture, 0, 0)

    love.graphics.setShader(prev_shader)
end

return DepthFountainLightFX
