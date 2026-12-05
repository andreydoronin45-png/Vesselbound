local HyperGonerBody, super = Class(Object, "HyperGonerBody")

function HyperGonerBody:init(x, y, on_swallow)
    super.init(self, 0, 0)
    self.layer = BATTLE_LAYERS["above_arena"] or 500

    self.on_swallow = on_swallow

    self.spr_skull    = Assets.getTexture("bullets/hypergoner/hypergoner_head")
    self.spr_horns    = Assets.getTexture("bullets/hypergoner/hypergoner_horns")
    self.spr_snout    = Assets.getTexture("bullets/hypergoner/hypergoner_face")
    self.spr_jaw      = Assets.getFrames("bullets/hypergoner/hypergoner_jaws")
    self.spr_open     = Assets.getTexture("bullets/hypergoner/hypergoner_attack")
    self.wave_shader  = Assets.getShader("wave")

    self.base_x = 320 - (self.spr_skull and self.spr_skull:getWidth() or 160)
    self.base_y = 40

    self.row_quads = {}
    if self.spr_open then
        local w, h = self.spr_open:getWidth(), self.spr_open:getHeight()
        for row = 0, h - 1 do
            self.row_quads[row] = love.graphics.newQuad(0, row, w, 1, w, h)
        end
    end

    local tex_w = self.spr_open and self.spr_open:getWidth()  or 160
    local tex_h = self.spr_open and self.spr_open:getHeight() or 160
    self.pad_x    = 120
    self.pad_y    = 60
    self.canvas_w = tex_w * 2 + self.pad_x * 2
    self.canvas_h = tex_h * 2 + self.pad_y * 2
    self.skull_canvas = love.graphics.newCanvas(self.canvas_w, self.canvas_h)

    self.wave_phase   = 1
    self.wave_freq    = 12
    self.wave_shift   = 1
    self.wave_stretch = 8

    self.snout_scale  = 0
    self.snout_offset = 0
    self.step         = 0
    self.alpha        = 0
    self.laugh_tick   = 0

    self.wait_ticks       = 0
    self.shard_ticks      = 0
    self.spawning_shards  = false
    self.suction_time     = 0
    self.suction_duration = 25.3
    self.swallowed        = false
    self.end_circle_time  = 0
end

function HyperGonerBody:hurtSoul()
    if not Game.battle or not Game.battle.soul then return end
    local soul = Game.battle.soul
    if (soul.inv_timer or 0) > 0 then return end

    soul.inv_timer = 1.0
    Assets.playSound("hurt")
    Game.battle:shakeCamera(4)

    for _, member in ipairs(Game.battle.party) do
        if member.chara and member.chara:getHealth() > 1 then
            member.chara:setHealth(1)
        end
    end
end

function HyperGonerBody:emitShards()
    if self.spawn_callback then
        self.spawn_callback()
    end
end

function HyperGonerBody:update()
    super.update(self)

    if self.step == 0 then
        self.alpha = self.alpha + 0.05 * DTMULT
        if self.alpha >= 1 then
            self.alpha = 1
            self.step = 1
            self.wait_ticks = 20
        end

    elseif self.step == 1 then
        self.wait_ticks = self.wait_ticks - DTMULT
        if self.wait_ticks <= 0 then
            pcall(function() Assets.playSound("sfx_hypergoner_laugh", 0.8) end)
            self.step = 2
        end

    elseif self.step == 2 then
        self.snout_offset = self.snout_offset - 3.5 * DTMULT
        self.snout_scale  = self.snout_scale  - 0.2 * DTMULT
        self.laugh_tick   = 0
        if self.snout_scale < -1 then
            self.step        = 3
            self.wait_ticks  = 75
            self.shard_ticks = 100
        end

    elseif self.step == 3 then
        self.laugh_tick   = self.laugh_tick + DTMULT
        self.snout_offset = self.snout_offset + (math.sin(self.laugh_tick / 1.5) * 8)   * DTMULT
        self.snout_scale  = self.snout_scale  + (math.sin(self.laugh_tick / 1.5) * 0.2) * DTMULT

        self.wait_ticks = self.wait_ticks - DTMULT
        if self.wait_ticks <= 0 then
            pcall(function() Assets.playSound("sfx_hypergoner_charge", 1.0) end)
            self.step = 4
        end

    elseif self.step == 4 or self.step == 5 then
        self.wave_phase = self.wave_phase + 1 * DTMULT
        if self.wave_shift < 80 then
            self.wave_shift = math.min(80, self.wave_shift + 0.5 * DTMULT)
        end

        if self.alpha > 0.22 then
            self.alpha = math.max(0.22, self.alpha - 0.02 * DTMULT)
        end

        local soul = Game.battle and Game.battle.soul

        if self.step == 4 then
            local extra      = math.max(0, (self.suction_time - self.suction_duration) * 30)
            local vortex_rad = math.max(20, extra / 1.5)

            if soul and soul.visible then
                if self.suction_time < self.suction_duration then
                    local dist = MathUtils.dist(soul.x, soul.y, 320, 200)
                    if dist <= math.max(10, vortex_rad - 5) then
                        self:hurtSoul()
                    end
                end

                local pulling_in = self.suction_time >= self.suction_duration
                local speed      = pulling_in and 6.5 or 1.1
                local dir        = MathUtils.angle(soul.x, soul.y, 320, 200)
                soul.x = soul.x + math.cos(dir) * speed * DTMULT
                soul.y = soul.y + math.sin(dir) * speed * DTMULT

                if pulling_in then
                    soul.can_move = false
                    local dist_mouth = MathUtils.dist(soul.x, soul.y, 320, 200)
                    local shrink     = MathUtils.clamp(dist_mouth / 120, 0, 1)
                    soul:setScale(shrink, shrink)
                    soul.rotation = soul.rotation + 0.3 * DTMULT

                    if dist_mouth <= 14 or shrink <= 0.05 then
                        soul.visible   = false
                        self.swallowed = true
                        self.step      = 5
                        if self.on_swallow then
                            self.on_swallow()
                        end
                    end
                end
            end

            self.suction_time = self.suction_time + DT

        elseif self.step == 5 then
            self.end_circle_time = self.end_circle_time + DT

            if not self.whiteout_overlay and Game.battle then
                local ov = Object(0, 0)
                ov.layer = 9998
                ov.draw = function(obj)
                    local ticks = self.end_circle_time * 30
                    local circle_alpha = MathUtils.clamp(ticks / 60, 0, 1)
                    local circle_rad = ticks / 1.5
                    Draw.setColor(1, 1, 1, circle_alpha)
                    love.graphics.circle("fill", 320, 200, circle_rad)

                    local flash_alpha = MathUtils.clamp((ticks - 30) / 140, 0, 1)
                    Draw.setColor(1, 1, 1, flash_alpha)
                    love.graphics.rectangle("fill", -10, -10, SCREEN_WIDTH + 20, SCREEN_HEIGHT + 20)
                    Object.draw(obj)
                end
                Game.battle:addChild(ov)
                self.whiteout_overlay = ov
            end
        end
    end

    if self.shard_ticks > 0 and self.step >= 3 and self.step <= 4 then
        self.shard_ticks = self.shard_ticks - DTMULT
        if self.shard_ticks <= 0 then
            self.spawning_shards = true
        end
    end

    if self.spawning_shards and self.step == 4
       and self.suction_time < self.suction_duration then
        self.shard_ticks = self.shard_ticks - DTMULT
        if self.shard_ticks <= 0 then
            self:emitShards()
            self.shard_ticks = 2
        end
    end

    if Game.battle and Game.battle.soul and Game.battle.soul.visible
       and self.suction_time < self.suction_duration then
        local soul = Game.battle.soul
        soul.x = MathUtils.clamp(soul.x, 8, SCREEN_WIDTH  - 8)
        soul.y = MathUtils.clamp(soul.y, 8, SCREEN_HEIGHT - 8)
    end
end

function HyperGonerBody:draw()
    if self.step < 4 then
        Draw.setColor(1, 1, 1, self.alpha)

        if self.spr_skull then
            Draw.draw(self.spr_skull, self.base_x, self.base_y + ((self.snout_offset * 1.5) / 6), 0, 2, 2)
        end
        if self.spr_horns then
            Draw.draw(self.spr_horns, self.base_x, self.base_y - ((self.snout_offset * 1.5) / 2), 0, 2, 2)
        end
        if self.spr_snout then
            Draw.draw(self.spr_snout, self.base_x + 88, self.base_y + 72 + (self.snout_offset * 0.6), 0, 2, 2 + (self.snout_scale * 0.6))
        end
        if self.spr_jaw and #self.spr_jaw > 0 then
            local frame = 1
            if self.step == 3 and #self.spr_jaw >= 2 then
                frame = (math.floor(self.laugh_tick / 3) % 2) + 1
            end
            Draw.draw(self.spr_jaw[frame], self.base_x + 104, (self.base_y + 248) - (self.snout_offset / 2), 0, 2, 2)
        end

    elseif self.step >= 4 then
        if self.spr_open then
            love.graphics.push("all")
            love.graphics.setCanvas(self.skull_canvas)
            love.graphics.clear(0, 0, 0, 0)
            love.graphics.origin()

            local h = self.spr_open:getHeight()
            local phase = self.wave_phase
            Draw.setColor(1, 1, 1, self.alpha)

            for row = 0, h - 1 do
                phase = phase + 1
                local quad = self.row_quads[row]
                if quad then
                    local shift_x = math.sin(phase / self.wave_freq) * self.wave_shift
                    local scale_y = 2 * (math.sin(phase) * self.wave_stretch)
                    Draw.draw(self.spr_open, quad, self.pad_x + shift_x, self.pad_y + (row * 2), 0, 2, scale_y)
                end
            end

            love.graphics.pop()

            if self.wave_shader then
                love.graphics.setShader(self.wave_shader)
                pcall(function()
                    self.wave_shader:send("wave_sine", Kristal.getTime() * 45)
                    self.wave_shader:send("wave_mag", MathUtils.clamp(self.wave_shift * 0.12, 1, 10))
                    self.wave_shader:send("wave_height", 2.0)
                    self.wave_shader:send("texsize", { self.canvas_w, self.canvas_h })
                end)
            end

            Draw.setColor(1, 1, 1, 1)
            Draw.draw(self.skull_canvas, self.base_x - self.pad_x, self.base_y - self.pad_y)

            if self.wave_shader then
                love.graphics.setShader()
            end
        end

        local wind_alpha = MathUtils.clamp(1 - self.alpha, 0, 0.85)
        love.graphics.setLineWidth(2)
        for _ = 1, 5 do
            local cx = 320 + MathUtils.random(-10, 10)
            local cy = 200 + MathUtils.random(-10, 10)
            Draw.setColor(1, 1, 1, wind_alpha)
            love.graphics.line(cx, cy, MathUtils.random(0, SCREEN_WIDTH), SCREEN_HEIGHT)
            love.graphics.line(cx, cy, MathUtils.random(0, SCREEN_WIDTH), 0)
            love.graphics.line(cx, cy, 0, MathUtils.random(0, SCREEN_HEIGHT))
            love.graphics.line(cx, cy, SCREEN_WIDTH, MathUtils.random(0, SCREEN_HEIGHT))
        end

        if self.step == 4 then
            local extra = math.max(0, (self.suction_time - self.suction_duration) * 30)
            local vortex_rad = math.max(20, extra / 1.5)
            Draw.setColor(0.65, 0.65, 0.65, 0.85)
            love.graphics.circle("line", 320, 200, vortex_rad, 16)
        end
    end

    super.draw(self)
end

function HyperGonerBody:onRemove(parent)
    if self.whiteout_overlay then
        self.whiteout_overlay:remove()
        self.whiteout_overlay = nil
    end
    super.onRemove(self, parent)
end

return HyperGonerBody