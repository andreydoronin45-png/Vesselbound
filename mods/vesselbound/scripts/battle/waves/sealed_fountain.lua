local SealedFountain, super = Class(Wave)

function SealedFountain:init()
    super.init(self)
    self.time = 12
    self.arena_width = 210
    self.arena_height = 210
end

function SealedFountain:onStart()
    self.arena = Game.battle.arena
    self.soul = Game.battle.soul

    self.layer = BATTLE_LAYERS["below_soul"] or (self.arena.layer + 1)

    self.flare_tex = Assets.getTexture("effects/vfx_star_b")
    if self.flare_tex then
        self.flare_tex:setFilter("linear", "linear")
    end

    self.total_layers = 36
    self.wave_layers = {}
    self.wave_speed = 0.55

    for idx = 1, self.total_layers do
        local inv_z = 1 / (1 + (idx - 1) * 0.28)
        table.insert(self.wave_layers, {
            index = idx,
            inv_z = inv_z,
            wave_phase = -(idx * 0.85)
        })
    end

    self.tunnel_bullets = {}

    self.timer:everyInstant(0.85, function()
        if not self.arena then return end

        Assets.playSound("noise", 0.3, 0.85)

        local total = 9
        local gap_start = MathUtils.randomInt(1, total)
        local gap_next = (gap_start % total) + 1
        local base_angle = MathUtils.random(0, math.pi * 2)

        for i = 1, total do
            if i ~= gap_start and i ~= gap_next then
                local angle = base_angle + (math.pi * 2 / total) * i
                local fire = self:spawnBullet("firebullet", self.arena.x, self.arena.y, angle, 1.5)
                fire:setScale(0.5, 0.5)
                fire.alpha = 0.4
                fire.disabled = true
                fire.can_graze = false
                fire.remove_offscreen = false
                table.insert(self.tunnel_bullets, fire)
            end
        end
    end)

    self.timer:every(1.3, function()
        if not self.arena or not self.soul then return end

        Assets.playSound("voice/ralsei", 1.0, 0.85)

        local aim_angle = MathUtils.angle(self.arena.x, self.arena.y, self.soul.x, self.soul.y)

        for _, spread in ipairs({-0.28, 0, 0.28}) do
            local fire = self:spawnBullet("firebullet", self.arena.x, self.arena.y, aim_angle + spread, 1.8)
            fire:setScale(0.5, 0.5)
            fire.alpha = 0.45
            fire.disabled = true
            fire.can_graze = false
            fire.remove_offscreen = false
            table.insert(self.tunnel_bullets, fire)
        end
    end)
end

function SealedFountain:update()
    super.update(self)

    for _, layer in ipairs(self.wave_layers) do
        layer.wave_phase = layer.wave_phase + (DTMULT * self.wave_speed)
    end

    if not self.arena or not self.soul then return end

    local cx, cy = self.arena.x, self.arena.y
    local max_dist = self.arena.width * 0.68

    local dx = cx - self.soul.x
    local dy = cy - self.soul.y
    local dist_to_center = math.sqrt(dx * dx + dy * dy)
    if dist_to_center > 4 then
        local pull = 0.75 * DTMULT
        self.soul.x = self.soul.x + (dx / dist_to_center) * pull
        self.soul.y = self.soul.y + (dy / dist_to_center) * pull
    end

    for i = #self.tunnel_bullets, 1, -1 do
        local b = self.tunnel_bullets[i]
        if b:isRemoved() then
            table.remove(self.tunnel_bullets, i)
        else
            local dist = MathUtils.dist(cx, cy, b.x, b.y)
            local progress = MathUtils.clamp(dist / max_dist, 0, 1.2)

            local scale = 0.5 + (progress * 1.8)
            b:setScale(scale, scale)
            b.physics.speed = 1.6 + (progress * 3.8)

            if progress >= 0.22 then
                b.alpha = 1.0
                b.disabled = false
                b.can_graze = true
            else
                b.alpha = 0.35 + (progress * 2.5)
            end

            if dist > max_dist + 30 then
                b:remove()
                table.remove(self.tunnel_bullets, i)
            end
        end
    end
end

function SealedFountain:draw()
    super.draw(self)

    if not self.arena then return end

    local cx, cy = self.arena.x, self.arena.y
    local aw = self.arena.width
    local ah = self.arena.height
    local sx, sy = self.arena:getLeft(), self.arena:getTop()

    love.graphics.stencil(function()
        love.graphics.rectangle("fill", sx, sy, aw, ah)
    end, "replace", 1)
    love.graphics.setStencilTest("greater", 0)

    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", sx, sy, aw, ah)

    for _, layer in ipairs(self.wave_layers) do
        local depth_t = (layer.index - 1) / math.max(1, self.total_layers - 1)
        local lum = (math.sin(layer.wave_phase * 0.08) + 1) * 0.5
        local depth_shade = 1.0 - math.sin(depth_t * math.pi) * 0.28 + (depth_t * depth_t * 0.25)
        local c = MathUtils.clamp(lum * depth_shade * 0.48, 0, 1)

        local lw = aw * layer.inv_z
        local lh = ah * layer.inv_z
        love.graphics.setColor(c, c, c, 1)
        love.graphics.rectangle("fill", cx - lw * 0.5, cy - lh * 0.5, lw, lh)
    end

    if self.flare_tex and #self.wave_layers > 0 then
        local deep = self.wave_layers[#self.wave_layers]
        local core_lum = (math.sin(deep.wave_phase * 0.08) + 1) * 0.5
        if core_lum > 0.15 then
            local t = Kristal.getTime()
            local fw, fh = self.flare_tex:getWidth(), self.flare_tex:getHeight()
            love.graphics.setBlendMode("add")

            local s1 = (aw / fw) * 0.45 * (0.8 + core_lum * 0.3)
            love.graphics.setColor(1, 1, 1, core_lum * 0.75)
            love.graphics.draw(self.flare_tex, cx, cy, math.sin(t * 0.8) * 0.15, s1, s1, fw * 0.5, fh * 0.5)

            local s2 = (aw / fw) * 0.30 * (0.75 + math.cos(t * 1.4) * 0.15)
            love.graphics.setColor(1, 1, 1, core_lum * 0.55)
            love.graphics.draw(self.flare_tex, cx, cy, (math.pi * 0.25) - math.sin(t * 0.9) * 0.15, s2, s2, fw * 0.5, fh * 0.5)

            love.graphics.setBlendMode("alpha")
        end
    end

    love.graphics.setStencilTest()
    love.graphics.setColor(1, 1, 1, 1)
end

return SealedFountain
