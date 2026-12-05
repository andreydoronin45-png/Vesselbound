---@class DepthFountain : Event
local DepthFountain, super = Class(Event, "depthfountain")

function DepthFountain:init(x, y, properties)
    super.init(self, x, y)

    self.properties = properties or {}

    self:setOrigin(0.5, 1)

    local base_w = self.properties["width"] or (self.properties["narrow"] and 120 or 260)
    self.width = base_w * 2
    self.height = (self.properties["height"] or 320) * 2

    self.top_taper = self.properties["taper"] or 0.78

    self.bg_texture = Assets.getTexture("world/events/darkfountain/bg")
    self.edge_texture = Assets.getTexture("world/events/darkfountain/edge" .. (self.properties["narrow"] and "_narrow" or ""))
    self.bottom_texture = Assets.getTexture("world/events/darkfountain/bottom" .. (self.properties["narrow"] and "_narrow" or ""))

    self.mask_fx = self:addFX(MaskFX(self))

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
end

function DepthFountain:onAdd(parent)
    super.onAdd(self, parent)
    self:setLayer(WORLD_LAYERS["bottom"])
end

function DepthFountain:onRemove(parent)
    super.onRemove(self, parent)
    if Game.world then
        for _, entity in ipairs(Game.world.children) do
            if entity:getFX("shadow") then
                entity:removeFX("shadow")
            end
            if entity:getFX("depthfountain_light") then
                entity:removeFX("depthfountain_light")
            end
        end
    end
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

function DepthFountain:drawEdgeLayer(color, alpha, x_offset, y_offset)
    Draw.setColor(color[1], color[2], color[3], alpha)

    local ew = self.edge_texture:getWidth()   
    local eh = self.edge_texture:getHeight()  
    local edge_h = eh * 2                     
    local half_w = ew * 0.5                  

    if not self.edge_left_quad then
        self.edge_left_quad = love.graphics.newQuad(0, 0, half_w, eh, ew, eh)
        self.edge_right_quad = love.graphics.newQuad(half_w, 0, half_w, eh, ew, eh)
    end

    local sx = 2.0
    local side_w = half_w * sx
    local step = 2
    local oy = math.floor(y_offset) % edge_h

    for y = 0, self.height - 1, step do
        local span_x, span_w, taper_scale = self:getSpanAtY(y)
        local off = x_offset * taper_scale

        local tex_y = ((y + oy) % edge_h) / 2
        self.edge_left_quad:setViewport(0, tex_y, half_w, 1)
        self.edge_right_quad:setViewport(half_w, tex_y, half_w, 1)

        love.graphics.draw(self.edge_texture, self.edge_left_quad, span_x + off, y, 0, sx, 2)
        love.graphics.draw(self.edge_texture, self.edge_right_quad, span_x + span_w - side_w + off, y, 0, sx, 2)
    end
end

function DepthFountain:update()
    self.siner = self.siner + DTMULT
    self.hscroll = self.hscroll + DTMULT
    self:setColor(1, 1, 1)
    self.bg_color = { 0, 0, 0 }
    self.shift = self.shift + (self.shift_speed * DT / 30)
    self.bg_siner = self.bg_siner + 0.0625 * DTMULT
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
    local pulse = 0.92 + math.sin(self.siner * 0.08) * 0.08
    love.graphics.setBlendMode("add")
    for c = 1, 4 do
        local ratio = (0.34 + c * 0.16) * pulse
        local bot_cw = math.min(self.width, self.width * ratio)
        local top_cw = math.min(top_w, top_w * ratio)
        local core_alpha = (0.18 / c) * self.eyebody
        Draw.setColor(ec[1], ec[2], ec[3], core_alpha)
        love.graphics.polygon("fill",
            (self.width - top_cw) * 0.5, 0,
            (self.width + top_cw) * 0.5, 0,
            (self.width + bot_cw) * 0.5, self.height,
            (self.width - bot_cw) * 0.5, self.height
        )
    end

    for s_idx = 1, 7 do
        local norm_offset = ((s_idx - 4) / 4.2) + math.sin(self.siner * 0.025 + s_idx * 1.7) * 0.08
        local top_sx = (self.width * 0.5) + norm_offset * (top_w * 0.55)
        local bot_sx = (self.width * 0.5) + norm_offset * (self.width * 0.55)
        local streak_alpha = (0.10 + 0.06 * math.sin(self.siner * 0.09 + s_idx * 2.1)) * self.eyebody

        Draw.setColor(0.75, 0.98, 1.0, streak_alpha)
        love.graphics.polygon("fill",
            top_sx - 2, 0,
            top_sx + 2, 0,
            bot_sx + 4, self.height,
            bot_sx - 4, self.height
        )
    end
    love.graphics.setBlendMode("alpha")

    local edge_y_offset = (self.bg_siner * 280) / 7

    self:drawEdgeLayer(ec, 1.0, 0, edge_y_offset)
    self:drawEdgeLayer(ec, 0.5, math.sin(self.siner / 16) * 12, edge_y_offset)
    self:drawEdgeLayer(ec, 0.5, -math.sin(self.siner / 16) * 12, edge_y_offset)

    local narrow_offset = self.properties["narrow"] and 140 or 0
    local bottom_expand = 1.22
    local bottom_w = self.width * bottom_expand
    local bottom_x = (self.width - bottom_w) * 0.5
    local bottom_scale_x = bottom_w / self.bottom_texture:getWidth()

    Draw.setColor(ec, 0.3)
    love.graphics.draw(self.bottom_texture, bottom_x, self.height - 280 - 8 + (math.sin(self.siner / 16) * 8) + narrow_offset, 0, bottom_scale_x, 2)
    Draw.setColor(ec, 0.5)
    love.graphics.draw(self.bottom_texture, bottom_x, self.height - 280 - 4 + (math.sin(self.siner / 16) * 4) + narrow_offset, 0, bottom_scale_x, 2)
    Draw.setColor(ec, 1.0)
    love.graphics.draw(self.bottom_texture, bottom_x, self.height - 280 + narrow_offset, 0, bottom_scale_x, 2)

    love.graphics.setBlendMode("add")
    for i = 1, 22 do
        local speed_mul = 0.006 + (i % 5) * 0.0022
        local cycle = ((self.siner * speed_mul) + i * 0.173) % 1
        local py = self.height * (1 - cycle)
        local _, span_w = self:getSpanAtY(py)
        local sway = math.sin(i * 2.7 + self.siner * 0.045) * (span_w * 0.34)
        local px = (self.width * 0.5) + sway

        local size = (i % 3 == 0) and 4 or 2
        local p_alpha = math.sin(cycle * math.pi) * 0.70 * self.eyebody

        Draw.setColor(0.85, 0.99, 1.0, p_alpha)
        love.graphics.rectangle("fill", math.floor(px), math.floor(py), size, size * 2)
    end
    love.graphics.setBlendMode("alpha")

    super.draw(self)
end

function DepthFountain:drawMask()
    local top_x, top_w = self:getSpanAtY(0)
    local outset = -1
    Draw.setColor(1, 1, 1)
    love.graphics.polygon("fill",
        top_x - outset * self.top_taper, 0,
        top_x + top_w + outset * self.top_taper, 0,
        self.width + outset, self.height,
        -outset, self.height
    )
end

return DepthFountain
