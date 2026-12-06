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

    self.color_presets = {
        blue   = { 0x00 / 255, 0xC5 / 255, 0xFF / 255 },
        purple = { 0xB8 / 255, 0x45 / 255, 0xFF / 255 },
        green  = { 0x18 / 255, 0xF0 / 255, 0x98 / 255 },
        yellow = { 0xFF / 255, 0xE2 / 255, 0x24 / 255 },
    }
    self.current_color = { 0x00 / 255, 0xC5 / 255, 0xFF / 255 }
    self.target_color = { 0x00 / 255, 0xC5 / 255, 0xFF / 255 }
    self.current_color_name = "blue"
    self.color_timer = 95
	
    self.shift = 0
    self.shift_speed = 0.1

    self.fountain_canvas = nil

    self.ambient_particles = {}
    self.particle_spawn_timer = 0

    self.flame_tendrils = {}
    self.flame_spawn_timer = 0

    self.shine_tex = Assets.getTexture("effects/explosion_vfx_shine")
    self.shine_bursts = {}
    self.shine_spawn_timer = 0

    for _ = 1, 6 do
        local is_center = MathUtils.random() < 0.5
        local side = (MathUtils.random() < 0.5) and -1 or 1
        table.insert(self.flame_tendrils, {
            is_center = is_center,
            side = side,
            y = MathUtils.random(self.height * 0.25, self.height * 0.95),
            vy = is_center and -MathUtils.random(0.22, 0.45) or -MathUtils.random(0.18, 0.38),
            reach = is_center and MathUtils.random(45, 95) or MathUtils.random(36, 78),
            height = is_center and MathUtils.random(170, 290) or MathUtils.random(65, 120),
            thick = is_center and MathUtils.random(28, 42) or 16,
            life = MathUtils.random(40, 120),
            max_life = MathUtils.random(240, 380),
            phase = MathUtils.random(0, math.pi * 2),
            freq = is_center and MathUtils.random(0.010, 0.020) or MathUtils.random(0.015, 0.028),
        })
    end
end

function DepthFountain:onAdd(parent)
    super.onAdd(self, parent)
    self:setLayer(WORLD_LAYERS["bottom"] - 1)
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
    return {
        self.current_color[1],
        self.current_color[2],
        self.current_color[3],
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

    self.color_timer = (self.color_timer or 0) - DTMULT
    if self.color_timer <= 0 then
        local roll = MathUtils.random()
        if roll < 0.14 and self.current_color_name ~= "yellow" then
            self.current_color_name = "yellow"
            self.target_color = self.color_presets.yellow
            self.color_timer = MathUtils.random(110, 150)
        else
            local candidates = {}
            for _, name in ipairs({ "blue", "purple", "green" }) do
                if name ~= self.current_color_name then
                    table.insert(candidates, name)
                end
            end
            local chosen = candidates[MathUtils.randomInt(1, #candidates)]
            self.current_color_name = chosen
            self.target_color = self.color_presets[chosen]
            self.color_timer = MathUtils.random(150, 210)
        end
    end

    local lerp_rate = 0.032 * DTMULT
    self.current_color[1] = MathUtils.lerp(self.current_color[1], self.target_color[1], lerp_rate)
    self.current_color[2] = MathUtils.lerp(self.current_color[2], self.target_color[2], lerp_rate)
    self.current_color[3] = MathUtils.lerp(self.current_color[3], self.target_color[3], lerp_rate)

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

    self.flame_tendrils = self.flame_tendrils or {}
    self.flame_spawn_timer = (self.flame_spawn_timer or 0) - DTMULT
    if self.flame_spawn_timer <= 0 then
        self.flame_spawn_timer = MathUtils.random(16, 32)

        local is_center = MathUtils.random() < 0.42
        local side = (MathUtils.random() < 0.5) and -1 or 1

        if is_center then
            local spawn_y = MathUtils.random(self.height * 0.45, self.height * 0.96)
            table.insert(self.flame_tendrils, {
                is_center = true,
                side = side,
                y = spawn_y,
                vy = -MathUtils.random(0.22, 0.45),
                reach = MathUtils.random(45, 95),
                height = MathUtils.random(170, 290),
                thick = MathUtils.random(28, 42),
                life = 0,
                max_life = MathUtils.random(240, 380),
                phase = MathUtils.random(0, math.pi * 2),
                freq = MathUtils.random(0.010, 0.020),
            })
        else
            local spawn_y = MathUtils.random(self.height * 0.25, self.height * 0.92)
            table.insert(self.flame_tendrils, {
                is_center = false,
                side = side,
                y = spawn_y,
                vy = -MathUtils.random(0.18, 0.38),
                reach = MathUtils.random(36, 78),
                height = MathUtils.random(60, 115),
                thick = 15,
                life = 0,
                max_life = MathUtils.random(200, 320),
                phase = MathUtils.random(0, math.pi * 2),
                freq = MathUtils.random(0.015, 0.028),
            })
        end
    end

    for i = #self.flame_tendrils, 1, -1 do
        local f = self.flame_tendrils[i]
        f.life = f.life + DTMULT
        f.y = f.y + f.vy * DTMULT
        if f.life >= f.max_life or f.y < -f.height then
            table.remove(self.flame_tendrils, i)
        end
    end

    self.shine_bursts = self.shine_bursts or {}
    self.shine_spawn_timer = (self.shine_spawn_timer or 0) - DTMULT
    if self.shine_spawn_timer <= 0 then
        self.shine_spawn_timer = MathUtils.random(30, 65)

        local is_group = MathUtils.random() < 0.45
        local count = is_group and MathUtils.randomInt(3, 5) or 1
        local base_y = MathUtils.random(self.height * 0.25, self.height * 0.90)
        local base_vy = -MathUtils.random(0.55, 1.10)
        local group_dir = (MathUtils.random() < 0.5) and -1 or 1
        local base_norm_x = MathUtils.random(-0.28, 0.28)

        for idx = 1, count do
            local offset_y = is_group and ((idx - 1) * MathUtils.random(14, 26)) or 0
            local offset_norm_x = is_group and (MathUtils.random(-0.14, 0.14)) or 0

            table.insert(self.shine_bursts, {
                norm_x = MathUtils.clamp(base_norm_x + offset_norm_x, -0.38, 0.38),
                y = base_y + offset_y,
                vy = base_vy + MathUtils.random(-0.08, 0.08),
                vx_norm = group_dir * MathUtils.random(0.0015, 0.0035),
                sway_phase = MathUtils.random(0, math.pi * 2),
                sway_amp = MathUtils.random(0.04, 0.09),
                scale = is_group and MathUtils.random(0.65, 1.15) or MathUtils.random(0.95, 1.55),
                life = -((idx - 1) * 6),
                max_life = MathUtils.random(75, 130),
            })
        end
    end

    for i = #self.shine_bursts, 1, -1 do
        local sb = self.shine_bursts[i]
        sb.life = sb.life + DTMULT

        if sb.life >= 0 then
            sb.y = sb.y + sb.vy * DTMULT
            sb.norm_x = sb.norm_x + sb.vx_norm * DTMULT

            if sb.norm_x > 0.38 then
                sb.norm_x = 0.38
                sb.vx_norm = -math.abs(sb.vx_norm)
            elseif sb.norm_x < -0.38 then
                sb.norm_x = -0.38
                sb.vx_norm = math.abs(sb.vx_norm)
            end

            local span_x, span_w = self:getSpanAtY(sb.y)
            local cur_norm = sb.norm_x + math.sin(sb.life * 0.05 + sb.sway_phase) * sb.sway_amp
            sb.x = span_x + span_w * (0.5 + cur_norm)
        end

        if sb.life >= sb.max_life or sb.y < 0 then
            table.remove(self.shine_bursts, i)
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

    Draw.setColor(self.bg_color)
    love.graphics.rectangle("fill", 0, 0, self.width, self.height)

    local bg_tw = self.bg_texture:getWidth() * 2
    local bg_th = self.bg_texture:getHeight() * 2
    local ox1 = (self.bg_scroll_x or 0) % bg_tw
    local oy1 = (self.bg_scroll_y or 0) % bg_th

    local up_oy = bg_th - oy1
    Draw.setColor(ec, 0.62 * self.eyebody)
    for x = -bg_tw + ox1, self.width, bg_tw do
        for y = -bg_th + up_oy, self.height, bg_th do
            love.graphics.draw(self.bg_texture, x, y, 0, 2, 2)
        end
    end

    local ox2 = bg_tw - ox1
    Draw.setColor(ec, 0.25 * self.eyebody)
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
        local core_alpha = (0.10 / c) * self.eyebody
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
        local streak_alpha = (0.08 + 0.05 * math.sin(self.siner * 0.09 + s_idx * 2.1)) * self.eyebody

        Draw.setColor(ec[1] * 0.4 + 0.6, ec[2] * 0.4 + 0.6, ec[3] * 0.4 + 0.6, streak_alpha)
        love.graphics.polygon("fill",
            top_sx - 2, 0,
            top_sx + 2, 0,
            bot_sx + 4, self.height,
            bot_sx - 4, self.height
        )
    end
    love.graphics.setBlendMode("alpha")

    local edge_y_offset = self.edge_scroll or 0
    self:drawEdgeLayer(ec, 0.9, 0, edge_y_offset)
    self:drawEdgeLayer(ec, 0.42, math.sin(self.siner / 16) * 12, edge_y_offset)
    self:drawEdgeLayer(ec, 0.42, -math.sin(self.siner / 16) * 12, edge_y_offset)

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
    local bottom_scale_y = 2.12

    Draw.setColor(ec, 0.35)
    love.graphics.draw(self.bottom_texture, bottom_x, self.height - 280 - 8 + (math.sin(self.siner / 16) * 8) + narrow_offset, 0, bottom_scale_x, bottom_scale_y)
    Draw.setColor(ec, 0.58)
    love.graphics.draw(self.bottom_texture, bottom_x, self.height - 280 - 4 + (math.sin(self.siner / 16) * 4) + narrow_offset, 0, bottom_scale_x, bottom_scale_y)
    Draw.setColor(ec, 1.0)
    love.graphics.draw(self.bottom_texture, bottom_x, self.height - 280 + narrow_offset, 0, bottom_scale_x, bottom_scale_y)
    love.graphics.setBlendMode("add")
    for i = 1, 22 do
        local speed_mul = 0.006 + (i % 5) * 0.0022
        local cycle = ((self.siner * speed_mul) + i * 0.173) % 1
        local py = self.height * (1 - cycle)
        local _, span_w = self:getSpanAtY(py)
        local sway = math.sin(i * 2.7 + self.siner * 0.045) * (span_w * 0.34)
        local px = (self.width * 0.5) + sway

        local size = (i % 3 == 0) and 4 or 2
        local p_alpha = math.sin(cycle * math.pi) * 0.65 * self.eyebody

        Draw.setColor(ec[1] * 0.3 + 0.7, ec[2] * 0.3 + 0.7, ec[3] * 0.3 + 0.7, p_alpha)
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
        local b_alpha = math.sin(b_cycle * math.pi) * 0.55 * self.eyebody

        Draw.setColor(ec[1], ec[2], ec[3], b_alpha * 0.28)
        love.graphics.circle("fill", bx, by_floor, r * 2.1)

        Draw.setColor(ec[1] * 0.5 + 0.5, ec[2] * 0.5 + 0.5, ec[3] * 0.5 + 0.5, b_alpha * 0.55)
        love.graphics.circle("fill", bx, by_floor, r * 1.2)

        Draw.setColor(0.95, 0.99, 1.0, b_alpha * 0.85)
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
    Draw.setColor(1, 1, 1, 0.72)
    Draw.draw(self.fountain_canvas, 0, 0)

    love.graphics.setBlendMode("add")
    DepthFountain.WAVE_SHADER:send("sine_mul", -1)
    Draw.setColor(1, 1, 1, 0.25)
    Draw.draw(self.fountain_canvas, 0, 0)

    love.graphics.setShader(prev_shader)

    Draw.setColor(ec[1], ec[2], ec[3], 0.06 * self.eyebody)
    for bx = -6, 6, 6 do
        for by = -4, 4, 4 do
            if bx ~= 0 or by ~= 0 then
                Draw.draw(self.fountain_canvas, bx, by)
            end
        end
    end

    for _, f in ipairs(self.flame_tendrils or {}) do
        local progress = f.life / f.max_life
        local fade_in = MathUtils.clamp(progress / 0.22, 0, 1)
        local fade_out = 1 - MathUtils.clamp((progress - 0.25) / 0.75, 0, 1)
        local base_alpha = fade_in * (fade_out * fade_out) * (f.is_center and 0.90 or 0.95) * self.eyebody

        if base_alpha > 0.01 then
            local segs = f.is_center and 28 or 16
            local cur_reach = f.reach * (0.45 + 0.55 * math.sin(progress * math.pi * 0.7))
            local max_thick = f.thick or 16

            for pass = 1, 2 do
                local width_mul = (pass == 1) and 1.0 or 0.42
                local pass_alpha = (pass == 1) and (base_alpha * 0.80) or base_alpha

                local vertices = {}
                for s = 0, segs do
                    local t = s / segs
                    local py = f.y - t * f.height
                    local span_x, span_w = self:getSpanAtY(py)
                    local core_x = span_x + span_w * 0.5

                    local center_x
                    local depth_alpha = 1.0

                    if f.is_center then
                        local twist_angle = (t * math.pi * 1.65 - f.life * f.freq + f.phase) * f.side
                        local orbit_radius = (span_w * 0.56) + (cur_reach * 0.30 * math.sin(t * math.pi))
                        center_x = core_x + math.sin(twist_angle) * orbit_radius

                        local z_facing = math.cos(twist_angle)
                        depth_alpha = (z_facing >= 0) and (0.80 + 0.20 * z_facing) or (0.30 + 0.50 * (1 + z_facing))
                    else
                        local edge_x = (f.side == -1) and span_x or (span_x + span_w)
                        local start_inset = -18
                        local ease_out = t * t * (3 - 2 * t)
                        local wave = math.sin(-f.life * f.freq + t * 4.2 + f.phase) * (10 * t)
                        center_x = edge_x + f.side * (start_inset + ease_out * (cur_reach - start_inset) + wave)
                    end

                    local profile = math.sin(t * math.pi) * math.pow(1 - t * 0.28, 0.7)
                    local half_thick = profile * max_thick * width_mul
                    local seg_alpha = pass_alpha * math.sin(t * math.pi) * depth_alpha

                    local r, g, b
                    if pass == 1 then
                        r, g, b = ec[1], ec[2], ec[3]
                    else
                        r, g, b = ec[1] * 0.25 + 0.75, ec[2] * 0.25 + 0.75, ec[3] * 0.25 + 0.75
                    end

                    table.insert(vertices, { center_x - half_thick, py, 0, 0, r, g, b, seg_alpha })
                    table.insert(vertices, { center_x + half_thick, py, 1, 0, r, g, b, seg_alpha })
                end

                if #vertices >= 4 then
                    local flame_mesh = love.graphics.newMesh(vertices, "strip", "stream")
                    love.graphics.draw(flame_mesh)
                    flame_mesh:release()
                end
            end
        end
    end

    local rot_90 = math.pi * 0.5
    local shine_w = self.shine_tex and self.shine_tex:getWidth() or 0
    local shine_h = self.shine_tex and self.shine_tex:getHeight() or 0

    for _, p in ipairs(self.ambient_particles) do
        local progress = p.life / p.max_life
        local fade_in = MathUtils.clamp(progress / 0.15, 0, 1)
        local fade_out = 1 - MathUtils.clamp((progress - 0.15) / 0.85, 0, 1)
        local alpha = fade_in * (fade_out * fade_out) * self.eyebody

        local px = math.floor(p.x)
        local py = math.floor(p.y)

        if p.kind == "orb" then
            local r = p.size * (0.9 + math.sin(p.life * 0.05 + p.phase) * 0.1)
            Draw.setColor(ec[1], ec[2], ec[3], alpha * 0.25)
            love.graphics.circle("fill", px, py, r * 2.1)

            Draw.setColor(ec[1] * 0.5 + 0.5, ec[2] * 0.5 + 0.5, ec[3] * 0.5 + 0.5, alpha * 0.55)
            love.graphics.circle("fill", px, py, r * 1.15)

            Draw.setColor(0.95, 0.99, 1.0, alpha * 0.85)
            love.graphics.circle("fill", px, py, r * 0.5)

            if self.shine_tex then
                local shine_pulse = 0.75 + 0.25 * math.sin(p.life * 0.09 + p.phase)
                local shine_scale = (r / 8.0) * shine_pulse
                Draw.setColor(ec[1] * 0.3 + 0.7, ec[2] * 0.3 + 0.7, ec[3] * 0.3 + 0.7, alpha * 0.85)
                love.graphics.draw(self.shine_tex, px, py, rot_90, shine_scale, shine_scale, shine_w * 0.5, shine_h * 0.5)
            end
        elseif p.kind == "spark" then
            Draw.setColor(ec[1] * 0.4 + 0.6, ec[2] * 0.4 + 0.6, ec[3] * 0.4 + 0.6, alpha * 0.75)
            love.graphics.rectangle("fill", px, py, p.size, p.size * 2)

            if self.shine_tex and p.size >= 4 then
                local shine_scale = 0.45 + 0.15 * math.sin(p.life * 0.1 + p.phase)
                Draw.setColor(ec[1] * 0.3 + 0.7, ec[2] * 0.3 + 0.7, ec[3] * 0.3 + 0.7, alpha * 0.7)
                love.graphics.draw(self.shine_tex, px + 2, py + 4, rot_90, shine_scale, shine_scale, shine_w * 0.5, shine_h * 0.5)
            end
        else
            local twinkle = 0.55 + 0.45 * math.sin(p.life * 0.06 + p.phase)
            Draw.setColor(ec[1] * 0.3 + 0.7, ec[2] * 0.3 + 0.7, ec[3] * 0.3 + 0.7, alpha * twinkle * 0.65)
            love.graphics.rectangle("fill", px, py, 2, 2)
        end
    end

    if self.shine_tex then
        for _, sb in ipairs(self.shine_bursts or {}) do
            if sb.life >= 0 and sb.x then
                local progress = sb.life / sb.max_life
                local pulse = math.sin(progress * math.pi)
                local alpha = pulse * 0.9 * self.eyebody
                local cur_scale = sb.scale * (0.55 + 0.55 * pulse)

                Draw.setColor(ec[1] * 0.35 + 0.65, ec[2] * 0.35 + 0.65, ec[3] * 0.35 + 0.65, alpha)
                love.graphics.draw(self.shine_tex, math.floor(sb.x), math.floor(sb.y), rot_90, cur_scale, cur_scale, shine_w * 0.5, shine_h * 0.5)
            end
        end
    end

    love.graphics.setBlendMode("alpha")
    Draw.setColor(1, 1, 1, 1)

    super.draw(self)
end

return DepthFountain