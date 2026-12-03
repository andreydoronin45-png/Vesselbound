local KnightFountainDive, super = Class(Bullet)

function KnightFountainDive:init(x, y, arena_height)
    super.init(self, x, y, "effects/knight_fountain")
    self:setScale(2)
    self:setHitbox(36, 40, 55, 50)
    self.sprite:stop()
    self.cyan_knife_destroyable = false
    self.destroy_on_hit = false
    self.can_graze = true
    self.tp = 0.25
    self.tick = 0
    self.animation_index = 0
    self.fall_scale = (arena_height or 300) / 108
    self.alpha = 1.4
    self.previous_y = y
    self.fading = false
    self.striking = false
    self.collider = nil
    self.physics.direction = math.pi / 2
    self.physics.speed = -7
    self.physics.friction = 0.4
    self.remove_offscreen = false
end

function KnightFountainDive:update()
    self.previous_y = self.y
    self.tick = self.tick + DTMULT

    if not self.telegraphed and self.tick >= 10 then
        self.telegraphed = true
        if self.wave then self.wave:showDiveWarning(self.x) end
    end
    if self.tick >= 2 and self.tick <= 22 then
        self.animation_index = 1
    elseif self.tick > 22 then
        self.animation_index = self.animation_index + 0.5 * DTMULT
    end
    self.sprite:setFrame(math.min(11, math.floor(self.animation_index) + 1))

    if not self.strike_started and self.animation_index > 2.5 then
        self.strike_started = true
        self.striking = true
        self:setHitbox(36, 40, 55, 50)
        self.physics.speed = 50 * self.fall_scale
        self.physics.friction = 10 * self.fall_scale
        Assets.playSound("knight_slash", 1.1, 0.9)
        if self.wave then self.wave:clearDiveWarning() end
    end
    if self.strike_started and self.physics.speed < 12 * self.fall_scale then
        self.fading = true
        self.physics.friction = 4 * self.fall_scale
        self.physics.speed = math.max(5 * self.fall_scale, self.physics.speed)
        self.alpha = self.alpha - (0.2 / self.fall_scale) * DTMULT
        if self.alpha <= 0.8 then
            self.collider = nil
            self.striking = false
        end
        if self.alpha <= 0 then
            self:remove()
            return
        end
    end
    super.update(self)
end

return KnightFountainDive
