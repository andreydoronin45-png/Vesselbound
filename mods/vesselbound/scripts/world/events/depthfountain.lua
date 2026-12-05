---@class DepthFountain : Event
local DepthFountain, super = Class(Event, "depthfountain")

function DepthFountain:init(x, y, properties)
    super.init(self, x, y)

    self.properties = properties or {}

    self:setOrigin(0.5, 1)

    local base_w = self.properties["width"] or (self.properties["narrow"] and 120 or 260)
    self.width = base_w * 2
    self.height = (self.properties["height"] or 320) * 2

    self.top_taper = self.properties["taper"] or 0.72

    self.bg_texture = Assets.getTexture("world/events/darkfountain/bg")
    self.edge_texture = Assets.getTexture("world/events/darkfountain/edge" .. (self.properties["narrow"] and "_narrow" or ""))
    self.bottom_texture = Assets.getTexture("world/events/darkfountain/bottom" .. (self.properties["narrow"] and "_narrow" or ""))

    self.bg_tex_w = self.bg_texture:getWidth()
    self.bg_tex_h = self.bg_texture:getHeight()

    self.mask_fx = self:addFX(MaskFX(self))
    local wave_shader = Assets.getShader("wave")
    if wave_shader then
        self.wave_fx = self:addFX(ShaderFX(wave_shader, {
            ["wave_sine"] = function() return self.siner * 0.8 end,
            ["wave_mag"] = 4,
            ["wave_height"] = 18,
            ["texsize"] = { SCREEN_WIDTH, SCREEN_HEIGHT }
        }), "fountain_wave")
    end

    self.siner = 0
    self.hscroll = 0
    self.bg_siner = 0

    self.eyebody = 1
    self.adjust = 0
    self.slowdown = 0
    self.bg_color = { 0, 0, 0 }

    self.palette = {
        { 0x00 / 255, 0xC5 / 255, 0xFF / 255 },
        { 0x08 / 255, 0xF0 / 255, 0xFF / 255 },
        { 0x00 / 255, 0xC5 / 255, 0xFF / 255 },
    }

    self.shift = 0
    self.shift_speed = 0.1

    if not DepthFountain._pixelate_shader then
        DepthFountain._pixelate_shader = love.graphics.newShader([[
            extern number blocks_x;
            extern number blocks_y;

            vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
                vec2 uv = vec2(
                    floor(texture_coords.x * blocks_x) / blocks_x,
                    floor(texture_coords.y * blocks_y) / blocks_y
                );
                return Texel(tex, uv) * color;
            }
        ]])
    end
	self.edge_canvas = nil
    self.edge_mesh = love.graphics.newMesh({
        {0, 0, 0, 0, 1, 1, 1, 1},
        {1, 0, 1, 0, 1, 1, 1, 1},
        {1, 1, 1, 1, 1, 1, 1, 1},
        {0, 1, 0, 1, 1, 1, 1, 1},
    }, "fan", "dynamic")

end

function DepthFountain:onAdd(parent)
    super.onAdd(self, parent)
    self:setLayer(WORLD_LAYERS["bottom"])
end

function DepthFountain:getPaletteColor(t)
    t = t % 1
    local count = #self.palette
    local scaled = t * count
    local i1 = math.floor(scaled) % count + 1
    local i2 = i1 % count + 1
    local frac = scaled - math.floor(scaled)
    local c1 = self.palette[i1]
    local c2 = self.palette[i2]
    return {
        c1[1] + (c2[1] - c1[1]) * frac,
        c1[2] + (c2[2] - c1[2]) * frac,
        c1[3] + (c2[3] - c1[3]) * frac,
    }
end

function DepthFountain:getSpanAtY(y)
    local t = MathUtils.clamp(y / math.max(1, self.height), 0, 1)
    local scale = MathUtils.lerp(self.top_taper, 1.0, t)
    local w = self.width * scale
    local left_x = (self.width - w) * 0.5
    return left_x, w, scale
end

function DepthFountain:drawBottomLayer(color, alpha, y_offset)
    Draw.setColor(color[1], color[2], color[3], alpha)
    local bottom_h = self.bottom_texture:getHeight() * 2
    local scale_x = self.width / self.bottom_texture:getWidth()
    love.graphics.setShader(DepthFountain._pixelate_shader)
    DepthFountain._pixelate_shader:send("blocks_x", self.width / 4)
    DepthFountain._pixelate_shader:send("blocks_y", bottom_h / 4)
    local narrow_offset = self.properties["narrow"] and 140 or 0
    love.graphics.draw(self.bottom_texture, 0,
        self.height - 280 + y_offset + narrow_offset, 0, scale_x, 2)
    love.graphics.setShader()
end

function DepthFountain:drawEdgeLayer(color, alpha, x_offset, y_offset)
    local cw = math.ceil(self.width)
    local ch = math.ceil(self.height)

    if not self.edge_canvas or self.edge_canvas:getWidth() ~= cw or self.edge_canvas:getHeight() ~= ch then
        self.edge_canvas = love.graphics.newCanvas(cw, ch)
    end

    love.graphics.push("all")
    Draw.pushCanvas(self.edge_canvas, { clear = true })
    love.graphics.setColor(1, 1, 1, 1)

    local edge_w = self.edge_texture:getWidth()
    local edge_h = self.edge_texture:getHeight() * 2
    local scale_x = cw / edge_w

    love.graphics.setShader(DepthFountain._pixelate_shader)
    DepthFountain._pixelate_shader:send("blocks_x", cw / 4)
    DepthFountain._pixelate_shader:send("blocks_y", edge_h / 4)

    local oy = math.floor(y_offset) % edge_h
    local y = -oy
    while y < ch do
        love.graphics.draw(self.edge_texture, 0, y, 0, scale_x, 2)
        y = y + edge_h
    end
    love.graphics.setShader()

    Draw.popCanvas()
    love.graphics.pop()

    local top_x, top_w = self:getSpanAtY(0)
    local top_off = x_offset * self.top_taper

    self.edge_mesh:setTexture(self.edge_canvas)
    self.edge_mesh:setVertices({
        { top_x + top_off,          0,           0, 0, 1, 1, 1, 1 },
        { top_x + top_w + top_off,  0,           1, 0, 1, 1, 1, 1 },
        { self.width + x_offset,    self.height, 1, 1, 1, 1, 1, 1 },
        { x_offset,                 self.height, 0, 1, 1, 1, 1, 1 },
    })

    Draw.setColor(color[1], color[2], color[3], alpha)
    love.graphics.draw(self.edge_mesh, 0, 0)
end

function DepthFountain:update()
    self.siner = self.siner + DTMULT
    self.hscroll = self.hscroll + DTMULT
    self:setColor(1, 1, 1)
    self.bg_color = { 0, 0, 0 }
    self.shift = self.shift + (self.shift_speed * DT / 30)
    self.bg_siner = self.bg_siner + 0.02 * DTMULT
    if self.bg_siner > 7 then
        self.bg_siner = self.bg_siner - 7
    end
    if self.hscroll > 240 then
        self.hscroll = self.hscroll - 240
    end
    if Game.world then
        local fc = self:getPaletteColor(self.shift)

        for _, entity in ipairs(Game.world.children) do
            if entity:includes(Character) then
                if not entity:getFX("depthfountain_light") and DepthFountainLightFX then
                    entity:addFX(DepthFountainLightFX(50), "depthfountain_light")
                end

                if not entity.no_shadow and FountainShadowFX then
                    local shadow_fx = entity:getFX("shadow")
                    if not shadow_fx then
                        shadow_fx = FountainShadowFX(0.75, {fc[1], fc[2], fc[3], 0.85}, 1, 100)
                        entity:addFX(shadow_fx, "shadow")
                    elseif shadow_fx.setHighlight then
                        shadow_fx:setHighlight(fc[1], fc[2], fc[3], 0.85)
                    end
                end
            end
        end
    end

    super.update(self)
end

function DepthFountain:draw()
    local ec = self:getPaletteColor(self.shift)

    Draw.setColor(self.bg_color)
    love.graphics.rectangle("fill", 0, 0, self.width, self.height)

    Draw.setColor(ec, 0.7 * self.eyebody)
    Draw.drawWrapped(self.bg_texture, true, true, -self.siner, -self.siner, 0, 2, 2)

    Draw.setColor(ec, 0.3 * self.eyebody)
    Draw.drawWrapped(self.bg_texture, true, true, self.hscroll - 240, self.siner, 0, 2, 2)

    local top_x, top_w = self:getSpanAtY(0)
    love.graphics.setBlendMode("add")
    for s = 1, 4 do
        local edge_w = s * 14
        local edge_alpha = 0.16 / s
        Draw.setColor(ec[1] * 0.6, ec[2] * 0.85, ec[3], edge_alpha)
        love.graphics.polygon("fill",
            top_x, 0,
            top_x + edge_w * self.top_taper, 0,
            edge_w, self.height,
            0, self.height
        )
        love.graphics.polygon("fill",
            top_x + top_w - edge_w * self.top_taper, 0,
            top_x + top_w, 0,
            self.width, self.height,
            self.width - edge_w, self.height
        )
    end

    local pulse = 0.90 + math.sin(self.siner * 0.08) * 0.10
    for c = 1, 4 do
        local ratio = (0.32 + c * 0.16) * pulse
        local bot_cw = math.min(self.width, self.width * ratio)
        local top_cw = math.min(top_w, top_w * ratio)
        local core_alpha = (0.20 / c) * self.eyebody
        Draw.setColor(ec[1], ec[2], ec[3], core_alpha)
        love.graphics.polygon("fill",
            (self.width - top_cw) * 0.5, 0,
            (self.width + top_cw) * 0.5, 0,
            (self.width + bot_cw) * 0.5, self.height,
            (self.width - bot_cw) * 0.5, self.height
        )
    end
    love.graphics.setBlendMode("alpha")

    local edge_offset = (self.bg_siner * 280) / 7

    self:drawEdgeLayer(ec, 1.0, 0, edge_offset)
    self:drawEdgeLayer(ec, 0.5, math.sin(self.siner / 16) * 12, edge_offset)
    self:drawEdgeLayer(ec, 0.5, -math.sin(self.siner / 16) * 12, edge_offset)

    self:drawBottomLayer(ec, 0.35, -12 + math.sin(self.siner / 40) * 12)
    self:drawBottomLayer(ec, 0.55, -6 + math.sin(self.siner / 40) * 6)
    self:drawBottomLayer(ec, 1.0, 0)

    love.graphics.setBlendMode("add")
    for i = 1, 14 do
        local cycle = ((self.siner * (0.008 + (i % 4) * 0.003)) + i * 0.19) % 1
        local py = self.height * (1 - cycle)
        local _, span_w = self:getSpanAtY(py)
        local px = (self.width * 0.5) + math.sin(i * 2.3 + self.siner * 0.04) * (span_w * 0.34)
        local p_alpha = math.sin(cycle * math.pi) * 0.55 * self.eyebody
        Draw.setColor(0.85, 0.98, 1.0, p_alpha)
        love.graphics.rectangle("fill", math.floor(px), math.floor(py), 3, 8)
    end
    love.graphics.setBlendMode("alpha")

    super.draw(self)
end

function DepthFountain:drawMask()
    local top_x, top_w = self:getSpanAtY(0)
    local inset = 24
    Draw.setColor(1, 1, 1)
    love.graphics.polygon("fill",
        top_x + inset * self.top_taper, 0,
        top_x + top_w - inset * self.top_taper, 0,
        self.width - inset, self.height,
        inset, self.height
    )
end

function DepthFountain:onRemove(parent)
    super.onRemove(self, parent)

    if Game.world then
        for _, entity in ipairs(Game.world.children) do
            if entity:getFX("depthfountain_light") then
                entity:removeFX("depthfountain_light")
            end
        end
    end
end

return DepthFountain
