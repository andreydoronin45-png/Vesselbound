---@class GonerBackgroundTest : Event
local GonerBackgroundTest, super = Class(Event)

local GonerPiece, piece_super = Class(Object)

function GonerPiece:init(sprite)
    piece_super.init(self, 160, 120)
    self.debug_select = false

    self.sprite = sprite

    local tex_w = sprite and sprite:getWidth() or 275
    local tex_h = sprite and sprite:getHeight() or 152
    self.base_ratio_x = 160 / tex_w
    self.base_ratio_y = 120 / tex_h

    self.xstretch = 1
    self.ystretch = 1
    self.stretch_speed = 0.005
    self.inherit_color = true

    self.life_progress = 0
    self.life_duration = 280
    self.max_alpha = 0.42
end

function GonerPiece:update()
    self.life_progress = self.life_progress + (DTMULT / self.life_duration)

    if self.life_progress >= 1 then
        self:remove()
        return
    end

    self.xstretch = self.xstretch + self.stretch_speed * DTMULT
    self.ystretch = self.ystretch + self.stretch_speed * DTMULT

    piece_super.update(self)
end

function GonerPiece:draw()
    if self.sprite then
        local r, g, b = self:getDrawColor()
        local p_alpha = self.parent and (select(4, self.parent:getDrawColor())) or 1

        local smooth_curve = 0.5 * (1 - math.cos(self.life_progress * math.pi * 2))
        local final_alpha = smooth_curve * self.max_alpha * p_alpha

        local scale_x = (1 + self.xstretch) * self.base_ratio_x
        local scale_y = (1 + self.ystretch) * self.base_ratio_y

        if self.life_progress > 0.25 then
            local chroma_alpha = final_alpha * 0.26 * math.sin(self.life_progress * math.pi)
            local chroma_offset = 1.0 + self.life_progress * 2.2

            love.graphics.setBlendMode("add")
            Draw.setColor(0.65, 0.65, 0.68, chroma_alpha)
            Draw.draw(self.sprite, -chroma_offset, 0, 0,  scale_x,  scale_y)
            Draw.draw(self.sprite, -chroma_offset, 0, 0, -scale_x,  scale_y)
            Draw.draw(self.sprite, -chroma_offset, 0, 0, -scale_x, -scale_y)
            Draw.draw(self.sprite, -chroma_offset, 0, 0,  scale_x, -scale_y)

            Draw.setColor(0.85, 0.85, 0.88, chroma_alpha * 0.85)
            Draw.draw(self.sprite, chroma_offset, 0, 0,  scale_x,  scale_y)
            Draw.draw(self.sprite, chroma_offset, 0, 0, -scale_x,  scale_y)
            Draw.draw(self.sprite, chroma_offset, 0, 0, -scale_x, -scale_y)
            Draw.draw(self.sprite, chroma_offset, 0, 0,  scale_x, -scale_y)
            love.graphics.setBlendMode("alpha")
        end

        Draw.setColor(r, g, b, final_alpha)
        Draw.draw(self.sprite, 0, 0, 0,  scale_x,  scale_y)
        Draw.draw(self.sprite, 0, 0, 0, -scale_x,  scale_y)
        Draw.draw(self.sprite, 0, 0, 0, -scale_x, -scale_y)
        Draw.draw(self.sprite, 0, 0, 0,  scale_x, -scale_y)

        Draw.setColor(1, 1, 1, 1)
    end
end

local PersistentGonerBG, bg_super = Class(Object)

function PersistentGonerBG:init()
    bg_super.init(self, 0, 0)

    self.persistent = true

    self:setScale(2)
    self:setParallax(0, 0)
    self:setLayer((WORLD_LAYERS["bottom"] or 0) - 1)

    self.sprite = Assets.getTexture("backgrounds/IMAGE_DEPTH_5-export")
    if not self.sprite then
        local path = Mod.info.path .. "/assets/sprites/backgrounds/IMAGE_DEPTH_5-export.png"
        if love.filesystem.getInfo(path) then
            self.sprite = love.graphics.newImage(path)
        end
    end

    self.shine_tex = Assets.getTexture("effects/explosion_vfx_shine")
    self.shine_bursts = {}
    self.shine_spawn_timer = 0

    self.eye_tex = Assets.getTexture("effects/fountain_eye")
    self.fountain_eyes = {}
    self.eye_spawn_timer = 15

    self.OBM = 0.5
    self.ob_depth = 0
    self.allowed_in_current_map = true
    self.siner = 0

    self.ambient_motes = {}
    for i = 1, 28 do
        table.insert(self.ambient_motes, {
            x = MathUtils.random(0, 320),
            y = MathUtils.random(0, 240),
            vx = MathUtils.random(-0.08, 0.08),
            vy = -MathUtils.random(0.06, 0.18),
            phase = MathUtils.random(0, math.pi * 2),
        })
    end

    self.timer = Timer()
    self.timer:every(40 / 30, function()
        self.ob_depth = self.ob_depth - 0.001
        local piece = self:addChild(GonerPiece(self.sprite))
        piece.stretch_speed = 0.01 * self.OBM
        piece.layer = self.ob_depth
    end)
    self:addChild(self.timer)
end

function PersistentGonerBG:update()
    bg_super.update(self)
    self.siner = self.siner + DTMULT

    for _, m in ipairs(self.ambient_motes) do
        m.x = (m.x + m.vx * DTMULT) % 320
        m.y = (m.y + m.vy * DTMULT) % 240
    end

    self.shine_spawn_timer = self.shine_spawn_timer - DTMULT
    if self.shine_spawn_timer <= 0 then
        self.shine_spawn_timer = MathUtils.random(35, 75)

        local is_group = MathUtils.random() < 0.45
        local count = is_group and MathUtils.randomInt(3, 4) or 1
        local base_x = MathUtils.random(25, 295)
        local base_y = MathUtils.random(30, 175)
        local dir_x = (MathUtils.random() < 0.5) and -1 or 1
        local base_vx = dir_x * MathUtils.random(0.10, 0.28)
        local base_vy = -MathUtils.random(0.12, 0.30)

        for idx = 1, count do
            local off_x = is_group and MathUtils.random(-22, 22) or 0
            local off_y = is_group and MathUtils.random(-14, 14) or 0

            table.insert(self.shine_bursts, {
                x = MathUtils.clamp(base_x + off_x, 15, 305),
                y = MathUtils.clamp(base_y + off_y, 15, 190),
                vx = base_vx + MathUtils.random(-0.04, 0.04),
                vy = base_vy + MathUtils.random(-0.04, 0.04),
                sway_phase = MathUtils.random(0, math.pi * 2),
                scale = is_group and MathUtils.random(0.32, 0.55) or MathUtils.random(0.45, 0.75),
                life = -((idx - 1) * 7),
                max_life = MathUtils.random(85, 145),
            })
        end
    end

    for i = #self.shine_bursts, 1, -1 do
        local sb = self.shine_bursts[i]
        sb.life = sb.life + DTMULT

        if sb.life >= 0 then
            sb.x = sb.x + (sb.vx + math.sin(sb.life * 0.04 + sb.sway_phase) * 0.08) * DTMULT
            sb.y = sb.y + sb.vy * DTMULT
        end

        if sb.life >= sb.max_life or sb.y < -10 or sb.x < -10 or sb.x > 330 then
            table.remove(self.shine_bursts, i)
        end
    end

    if self.eye_tex then
        self.eye_spawn_timer = self.eye_spawn_timer - DTMULT
        if self.eye_spawn_timer <= 0 and #self.fountain_eyes < 6 then
            self.eye_spawn_timer = MathUtils.random(35, 75)

            local side = (MathUtils.random() < 0.5) and -1 or 1
            local spawn_x = 160 + side * MathUtils.random(32, 135)
            local spawn_y = MathUtils.random(28, 165)

            table.insert(self.fountain_eyes, {
                x = spawn_x,
                y = spawn_y,
                base_y = spawn_y,
                scale = MathUtils.random(0.65, 1.05),
                life = 0,
                max_life = MathUtils.random(160, 260),
                phase = MathUtils.random(0, math.pi * 2),
            })
        end

        for i = #self.fountain_eyes, 1, -1 do
            local eye = self.fountain_eyes[i]
            eye.life = eye.life + DTMULT
            eye.y = eye.base_y + math.sin(eye.life * 0.03 + eye.phase) * 3.5

            if eye.life >= eye.max_life then
                table.remove(self.fountain_eyes, i)
            end
        end
    end

    if Game.world and Game.world.map and not self.allowed_in_current_map then
        if Game.world.persistent_goner_bg == self then
            Game.world.persistent_goner_bg = nil
        end
        self:remove()
    end
end
function PersistentGonerBG:drawAurora(alpha_mul)
    local segs = 36
    love.graphics.setBlendMode("add")

    for band = 1, 3 do
        local vertices = {}
        local base_y = 32 + (band - 1) * 34
        local band_height = 46 + band * 12
        local speed = 0.014 + band * 0.004
        local phase = band * 2.15
        local max_band_alpha = (0.13 - band * 0.022) * alpha_mul

        for s = 0, segs do
            local t = s / segs
            local x = -10 + t * 340

            local wave_y = math.sin(t * 5.2 + self.siner * speed + phase) * 14
                         + math.cos(t * 9.5 - self.siner * (speed * 0.7) + phase) * 6

            local shimmer = 0.45 + 0.55 * math.max(0, math.sin(t * 14.0 - self.siner * 0.035 + band * 1.3))
            local edge_fade = math.sin(t * math.pi)
            local a_mid = max_band_alpha * shimmer * edge_fade

            local top_y = base_y + wave_y - band_height * 0.45
            local mid_y = base_y + wave_y + band_height * 0.15

            local shade = 0.72 + band * 0.07

            table.insert(vertices, { x, top_y, t, 0, shade, shade, shade + 0.02, 0.0 })
            table.insert(vertices, { x, mid_y, t, 0.6, shade, shade, shade + 0.03, a_mid })
        end

        if #vertices >= 4 then
            local mesh_top = love.graphics.newMesh(vertices, "strip", "stream")
            love.graphics.draw(mesh_top)
            mesh_top:release()
        end

        local bot_vertices = {}
        for s = 0, segs do
            local t = s / segs
            local x = -10 + t * 340
            local wave_y = math.sin(t * 5.2 + self.siner * speed + phase) * 14
                         + math.cos(t * 9.5 - self.siner * (speed * 0.7) + phase) * 6
            local shimmer = 0.45 + 0.55 * math.max(0, math.sin(t * 14.0 - self.siner * 0.035 + band * 1.3))
            local edge_fade = math.sin(t * math.pi)
            local a_mid = max_band_alpha * shimmer * edge_fade

            local mid_y = base_y + wave_y + band_height * 0.15
            local bot_y = base_y + wave_y + band_height * 0.55
            local shade = 0.72 + band * 0.07

            table.insert(bot_vertices, { x, mid_y, t, 0.6, shade, shade, shade + 0.03, a_mid })
            table.insert(bot_vertices, { x, bot_y, t, 1.0, shade, shade, shade + 0.02, 0.0 })
        end

        if #bot_vertices >= 4 then
            local mesh_bot = love.graphics.newMesh(bot_vertices, "strip", "stream")
            love.graphics.draw(mesh_bot)
            mesh_bot:release()
        end
    end

    love.graphics.setBlendMode("alpha")
end

function PersistentGonerBG:draw()
    local r, g, b, a = self:getDrawColor()

    self:drawAurora(a)

    bg_super.draw(self)

    love.graphics.setBlendMode("add")

    -- 1. Пепельно-белые пылинки по всему фону
    for _, m in ipairs(self.ambient_motes) do
        local twinkle = 0.45 + 0.55 * math.sin(self.siner * 0.05 + m.phase)
        local ma = twinkle * 0.55 * a
        Draw.setColor(0.88, 0.88, 0.90, ma)
        love.graphics.rectangle("fill", math.floor(m.x), math.floor(m.y), 1, 1)
    end

    if self.shine_tex then
        local sw = self.shine_tex:getWidth()
        local sh = self.shine_tex:getHeight()
        local rot_90 = math.pi * 0.5

        for _, sb in ipairs(self.shine_bursts) do
            if sb.life >= 0 then
                local progress = sb.life / sb.max_life
                local pulse = math.sin(progress * math.pi)
                local sa = pulse * 0.78 * a
                local cur_scale = sb.scale * (0.55 + 0.55 * pulse)

                Draw.setColor(0.92, 0.92, 0.94, sa)
                love.graphics.draw(self.shine_tex, math.floor(sb.x), math.floor(sb.y), rot_90, cur_scale, cur_scale, sw * 0.5, sh * 0.5)
            end
        end
    end

    if self.eye_tex then
        local ew = self.eye_tex:getWidth()
        local eh = self.eye_tex:getHeight()

        for _, eye in ipairs(self.fountain_eyes) do
            local progress = eye.life / eye.max_life
            local fade = math.sin(progress * math.pi)
            local ea = (fade * fade) * 0.42 * a
            local pulse = 1.0 + math.sin(eye.life * 0.06 + eye.phase) * 0.04

            local ex = math.floor(eye.x)
            local ey = math.floor(eye.y)

            Draw.setColor(0.75, 0.75, 0.78, ea * 0.35)
            love.graphics.draw(self.eye_tex, ex, ey, 0, eye.scale * 1.18 * pulse, eye.scale * 1.18 * pulse, ew * 0.5, eh * 0.5)

            Draw.setColor(0.92, 0.92, 0.95, ea)
            love.graphics.draw(self.eye_tex, ex, ey, 0, eye.scale * pulse, eye.scale * pulse, ew * 0.5, eh * 0.5)
        end
    end

    love.graphics.setBlendMode("alpha")

    for v = 1, 5 do
        local pad = v * 6
        local va = (6 - v) * 0.06 * a
        Draw.setColor(0, 0, 0, va)
        love.graphics.setLineWidth(pad)
        love.graphics.rectangle("line", 0, 0, 320, 240)
    end
    love.graphics.setLineWidth(1)
    Draw.setColor(1, 1, 1, 1)
end

function GonerBackgroundTest:init(data)
    super.init(self, data)
    self.visible = false
end

function GonerBackgroundTest:onAdd(parent)
    super.onAdd(self, parent)

    if Game.world then
        if not Game.world.persistent_goner_bg or Game.world.persistent_goner_bg:isRemoved() then
            local bg = PersistentGonerBG()
            Game.world:addChild(bg)
            Game.world.persistent_goner_bg = bg
        end

        Game.world.persistent_goner_bg.allowed_in_current_map = true
    end
end

function GonerBackgroundTest:onRemove(parent)
    super.onRemove(self, parent)
    if Game.world and Game.world.persistent_goner_bg then
        Game.world.persistent_goner_bg.allowed_in_current_map = false
    end
end

return GonerBackgroundTest
