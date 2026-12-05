local GiantSword, super = Class(Bullet)

function GiantSword:init(x, y, dir)
    super.init(self, x, y, "bullets/swing_bullet")
    self:setScale(6)
    self.physics.direction = dir
    self.physics.speed = 10.5
    self.rotation = dir
    self.collider = ColliderGroup(self, {
        Hitbox(self, 0, 0, 1, 1),
        Hitbox(self, 0, 1, 2, 1),
        Hitbox(self, 0, 2, 3, 1),
        Hitbox(self, 1, 3, 4, 1),
        Hitbox(self, 1, 4, 5, 1),
        Hitbox(self, 2, 5, 5, 1),
        Hitbox(self, 3, 6, 5, 1),
        Hitbox(self, 4, 7, 5, 1),
        Hitbox(self, 5, 8, 5, 1),
        Hitbox(self, 6, 9, 5, 1),
        Hitbox(self, 7, 10, 5, 1),
        Hitbox(self, 8, 11, 5, 1),
        Hitbox(self, 9, 12, 5, 1),
        Hitbox(self, 10, 13, 5, 1),
        Hitbox(self, 11, 14, 5, 1),
        Hitbox(self, 12, 15, 4, 2),
        Hitbox(self, 11, 17, 5, 1),
        Hitbox(self, 10, 18, 5, 1),
        Hitbox(self, 9, 19, 5, 1),
        Hitbox(self, 8, 20, 5, 1),
        Hitbox(self, 7, 21, 5, 1),
        Hitbox(self, 6, 22, 5, 1),
        Hitbox(self, 5, 23, 5, 1),
        Hitbox(self, 4, 24, 5, 1),
        Hitbox(self, 3, 25, 5, 1),
        Hitbox(self, 2, 26, 5, 1),
        Hitbox(self, 1, 27, 5, 1),
        Hitbox(self, 1, 28, 4, 1),
        Hitbox(self, 0, 29, 3, 1),
        Hitbox(self, 0, 30, 2, 1),
        Hitbox(self, 0, 31, 1, 1),
    })
    self.cyan_slow_immune = true
    self.knight_clash_required = true
    self.cyan_knife_destroyable = true
    self.can_graze = false
    self.destroy_on_hit = true
end

function GiantSword:onCyanClash(source)
    if self.clashing then return end
    local soul = Game.battle and Game.battle.soul
    if not soul then return end
    self.clashing = true
    self.cyan_knife_destroyable = false
    self.physics.speed = 0
    self.collider = nil
    self.clash_soul = soul
    soul.knight_clash = self
    self:shake(2, 1, 0, 1/30, true)
    soul:shake(2, 1, 0, 1/30, true)
    Assets.playSound("knight_slash", 1, 0.7)
    self.wave.timer:after(0.5, function()
        if not self.parent then return end
        local x, y, rotation = self.x, self.y, self.rotation
        local wave = self.wave
        self:releaseClash()
        self:remove()
        wave:clashExplosion(x, y, rotation)
        CyanSoulBreak.spawnReward({x = x, y = y}, 5)
    end)
end

function GiantSword:releaseClash()
    local soul = self.clash_soul
    if soul and soul.knight_clash == self then
        soul.knight_clash = nil
        soul:stopShake()
    end
end

function GiantSword:onRemove(parent)
    self:releaseClash()
    super.onRemove(self, parent)
end

return GiantSword
