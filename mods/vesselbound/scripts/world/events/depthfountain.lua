---@class DepthFountain : Event
local DepthFountain, super = Class(Event, "depthfountain")

DepthFountain.WAVE_SHADER = love.graphics.newShader([[
    extern number bg_sine;
    extern number bg_mag;
    extern number wave_height;
    extern number sine_mul;
    extern vec2 texsize;
    vec4 effect( vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords )
    {
        number i = texture_coords.y * texsize.y;
        number bg_minus = ((bg_mag * (i / wave_height)) * 1.3);
        number wave_mag = max(0.0, bg_mag - bg_minus);
        vec2 coords = vec2(
            max(0.0, min(1.0, texture_coords.x + (sine_mul * sin((i / 8.0) + (bg_sine / 30.0)) * wave_mag) / texsize.x)),
            max(0.0, min(1.0, texture_coords.y + 0.0))
        );
        return Texel(texture, coords) * color;
    }
]])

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

    self.fountain_canvas = nil
	
	self.ambient_particles = {}
    self.particle_spawn_timer = 0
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
        self.edge_left_quad = love.graphics.newQuad(0, 0, half_w, 1, ew, eh)
        self.edge_right_quad = love.graphics.newQuad(half_w, 0, half_w, 1, ew, eh)
    end

    local sx = 2.0
    local side_w = half_w * sx
    local step = 2
    local oy = math.floor(y_offset) % edge_h

    for y = 0, self.height - 1, step do
        local span_x, span_w, taper_scale = self:getSpanAtY(y)
        local off = x_offset * taper_scale

        local tex_y = math.floor(((y + oy) % edge_h) / 2) % eh
        self.edge_left_quad:setViewport(0, tex_y, half_w, 1)
        self.edge_right_quad:setViewport(half_w, tex_y, half_w, 1)

        love.graphics.draw(self.edge_texture, self.edge_left_quad, span_x + off, y, 0, sx, 2)
        love.graphics.draw(self.edge_texture, self.edge_right_quad, span_x + span_w - side_w + off, y, 0, sx, 2)
    end
end

function DepthFountain:update()
    self.siner = self.siner + DTMULT
    self:setColor(1, 1, 1)
    self.bg_color = { 0, 0, 0 }
    self.shift = (self.shift + (self.shift_speed * DT / 30)) % 1

    local edge_h = (self.edge_texture and self.edge_texture:getHeight() or 140) * 2
    self.edge_scroll = ((self.edge_scroll or 0) + 0.8 * DTMULT) % edge_h

    local bg_w = (self.bg_texture and self.bg_texture:getWidth() or 120) * 2
    local bg_h = (self.bg_texture and self.bg_texture:getHeight() or 120) * 2
    self.bg_scroll_x = ((self.bg_scroll_x or 0) + DTMULT) % bg_w
    self.bg_scroll_y = ((self.bg_scroll_y or 0) + DTMULT) % bg_h

    self.ambient_particles = self.ambient_particles or {}
    self.particle_spawn_timer = (self.particle_spawn_timer or 0) - DTMULT
    if self.particle_spawn_timer <= 0 then
        self.particle_spawn_timer = MathUtils.random(3, 10)

        local kinds = { "orb", "spark", "dust", "dust" }
        local kind = kinds[MathUtils.randomInt(1, #kinds)]
        local spawn_y = MathUtils.random(self.height * 0.12, self.height * 0.94)
        local _, span_w = self:getSpanAtY(spawn_y)

        local dir = (MathUtils.random() < 0.5) and -1 or 1
        local start_x = (self.width * 0.5) + dir * MathUtils.random(span_w * 0.35, span_w * 0.52)

        local max_life
        if kind == "orb" then
            max_life = MathUtils.random(180, 320)
        elseif kind == "spark" then
            max_life = MathUtils.random(130, 260)
        else
            max_life = MathUtils.random(160, 360)
        end

        table.insert(self.ambient_particles, {
            kind = kind,
            x = start_x,
            y = spawn_y,
            vx = dir * MathUtils.random(0.65, 1.35), 
            vy = -MathUtils.random(0.20, 0.55),      
            life = 0,
            max_life = max_life,
            size = (kind == "orb") and MathUtils.random(3.5, 6.5) or ((MathUtils.random() < 0.35) and 4 or 2),
            phase = MathUtils.random(0, math.pi * 2),
        })
    end

    for i = #self.ambient_particles, 1, -1 do
        local p = self.ambient_particles[i]
        p.life = p.life + DTMULT
        p.x = p.x + p.vx * DTMULT
        p.y = p.y + (p.vy + math.sin(p.life * 0.03 + p.phase) * 0.08) * DTMULT
        p.vx = p.vx * (1 - 0.002 * DTMULT)

        if p.life >= p.max_life then
            table.remove(self.ambient_particles, i)
        end
    end

    if Game.world then
        for _, entity in ipairs(Game.world.children) do
            if entity:includes(Character) then
                if entity:getFX("shadow") then
                    entity:removeFX("shadow")
                end
                if not entity:getFX("depthfountain_light") and DepthFountainLightFX then
                    entity:addFX(DepthFountainLightFX(50), "depthfountain_light")
                end
            end
        end
    end

    super.update(self)
end

function DepthFountain:draw()
    local cw = math.ceil(self.width)
    local ch = math.ceil(self.height)

    local ec = self:getPaletteColor(self.shift)
    love.graphics.setBlendMode("add")
    for st = 1, 28 do
        local side = (st % 2 == 0) and 1 or -1
        local star_x = (self.width * 0.5) + side * (self.width * 0.42 + ((st * 73) % 240))
        local star_y = ((st * 137) % math.max(1, self.height - 40)) + 20

        local twinkle = math.max(0, math.sin(self.siner * (0.025 + (st % 5) * 0.008) + st * 1.9))
        local star_alpha = (twinkle * twinkle) * 0.75 * self.eyebody

        if star_alpha > 0.05 then
            Draw.setColor(ec[1] * 0.4 + 0.6, ec[2] * 0.4 + 0.6, 1.0, star_alpha)
            love.graphics.rectangle("fill", math.floor(star_x), math.floor(star_y), 2, 2)

            if st % 4 == 0 and twinkle > 0.7 then
                Draw.setColor(0.85, 0.98, 1.0, star_alpha * 0.5)
                love.graphics.rectangle("fill", math.floor(star_x) - 2, math.floor(star_y), 6, 2)
                love.graphics.rectangle("fill", math.floor(star_x), math.floor(star_y) - 2, 2, 6)
            end
        end
    end
    love.graphics.setBlendMode("alpha")

    if not self.fountain_canvas or self.fountain_canvas:getWidth() ~= cw or self.fountain_canvas:getHeight() ~= ch then
        self.fountain_canvas = love.graphics.newCanvas(cw, ch)
    end

    love.graphics.push("all")
    Draw.pushCanvas(self.fountain_canvas, { clear = true })

    local ec = self:getPaletteColor(self.shift)

    Draw.setColor(self.bg_color)
    love.graphics.rectangle("fill", 0, 0, self.width, self.height)

    local bg_tw = self.bg_texture:getWidth() * 2
    local bg_th = self.bg_texture:getHeight() * 2
    local ox1 = (self.bg_scroll_x or 0) % bg_tw
    local oy1 = (self.bg_scroll_y or 0) % bg_th

    local up_oy = bg_th - oy1
    Draw.setColor(ec, 0.7 * self.eyebody)
    for x = -bg_tw + ox1, self.width, bg_tw do
        for y = -bg_th + up_oy, self.height, bg_th do
            love.graphics.draw(self.bg_texture, x, y, 0, 2, 2)
        end
    end

    local ox2 = bg_tw - ox1
    Draw.setColor(ec, 0.3 * self.eyebody)
    for x = -bg_tw + ox2, self.width, bg_tw do
        for y = -bg_th + oy1, self.height, bg_th do
            love.graphics.draw(self.bg_texture, x, y, 0, 2, 2)
        end
    end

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

    local edge_y_offset = self.edge_scroll or 0
    self:drawEdgeLayer(ec, 1.0, 0, edge_y_offset)
    self:drawEdgeLayer(ec, 0.5, math.sin(self.siner / 16) * 12, edge_y_offset)
    self:drawEdgeLayer(ec, 0.5, -math.sin(self.siner / 16) * 12, edge_y_offset)

    local overlap = 2
    Draw.setColor(0, 0, 0, 1)
    love.graphics.polygon("fill",
        -20, 0,
        top_x + overlap, 0,
        overlap, self.height,
        -20, self.height
    )
    love.graphics.polygon("fill",
        top_x + top_w - overlap, 0,
        self.width + 20, 0,
        self.width + 20, self.height,
        self.width - overlap, self.height
    )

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
	
    for b = 1, 12 do
        local b_speed = 0.0035 + (b % 4) * 0.0014
        local b_cycle = ((self.siner * b_speed) + b * 0.237) % 1
        local by = self.height * (1 - b_cycle)
        local _, span_w = self:getSpanAtY(by)

        local b_sway = math.sin(b * 1.9 + self.siner * 0.03) * (span_w * 0.36)
        local bx = math.floor((self.width * 0.5) + b_sway)
        local by_floor = math.floor(by)

        local base_r = 4 + (b % 3) * 2.5
        local b_pulse = 0.85 + math.sin(self.siner * 0.1 + b * 2.1) * 0.15
        local r = base_r * b_pulse
        local b_alpha = math.sin(b_cycle * math.pi) * 0.65 * self.eyebody

        Draw.setColor(0.05, 0.78, 1.0, b_alpha * 0.32)
        love.graphics.circle("fill", bx, by_floor, r * 2.1)

        Draw.setColor(0.25, 0.92, 1.0, b_alpha * 0.65)
        love.graphics.circle("fill", bx, by_floor, r * 1.2)

        Draw.setColor(0.88, 0.99, 1.0, b_alpha)
        love.graphics.circle("fill", bx, by_floor, r * 0.55)
    end

    love.graphics.setBlendMode("alpha")

    Draw.popCanvas()
    love.graphics.pop()

    local prev_shader = love.graphics.getShader()
    love.graphics.setShader(DepthFountain.WAVE_SHADER)
    DepthFountain.WAVE_SHADER:send("bg_sine", self.siner * 0.85)
    DepthFountain.WAVE_SHADER:send("bg_mag", 8)
    DepthFountain.WAVE_SHADER:send("wave_height", ch)
    DepthFountain.WAVE_SHADER:send("texsize", { cw * 0.5, ch * 0.5 })

    DepthFountain.WAVE_SHADER:send("sine_mul", 1)
    Draw.setColor(1, 1, 1, 0.85)
    Draw.draw(self.fountain_canvas, 0, 0)

    love.graphics.setBlendMode("add")
    DepthFountain.WAVE_SHADER:send("sine_mul", -1)
    Draw.setColor(1, 1, 1, 0.45)
    Draw.draw(self.fountain_canvas, 0, 0)
    love.graphics.setBlendMode("alpha")

    love.graphics.setShader(prev_shader)
    Draw.setColor(1, 1, 1, 1)

    local ec = self:getPaletteColor(self.shift)
    love.graphics.setBlendMode("add")

    for _, p in ipairs(self.ambient_particles) do
        local progress = p.life / p.max_life
        local fade_in = MathUtils.clamp(progress / 0.15, 0, 1)
        local fade_out = 1 - MathUtils.clamp((progress - 0.15) / 0.85, 0, 1)
        local alpha = fade_in * (fade_out * fade_out) * self.eyebody

        local px = math.floor(p.x)
        local py = math.floor(p.y)

        if p.kind == "orb" then
            local r = p.size * (0.9 + math.sin(p.life * 0.05 + p.phase) * 0.1)
            Draw.setColor(0.05, 0.78, 1.0, alpha * 0.25)
            love.graphics.circle("fill", px, py, r * 2.1)

            Draw.setColor(0.25, 0.92, 1.0, alpha * 0.55)
            love.graphics.circle("fill", px, py, r * 1.15)

            Draw.setColor(0.88, 0.99, 1.0, alpha * 0.85)
            love.graphics.circle("fill", px, py, r * 0.5)
        elseif p.kind == "spark" then
            Draw.setColor(ec[1] * 0.4 + 0.55, ec[2] * 0.4 + 0.6, 1.0, alpha * 0.75)
            love.graphics.rectangle("fill", px, py, p.size, p.size * 2)
        else
            local twinkle = 0.55 + 0.45 * math.sin(p.life * 0.06 + p.phase)
            Draw.setColor(0.78, 0.96, 1.0, alpha * twinkle * 0.65)
            love.graphics.rectangle("fill", px, py, 2, 2)
        end
    end

    love.graphics.setBlendMode("alpha")
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)
end

return DepthFountain
