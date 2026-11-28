local KnightExplosionStar, super = Class(Bullet)

function KnightExplosionStar:init(x, y, angle)
    super.init(self, x, y, "bullets/explosion_star")
    self:setOrigin(0.5, 0.5)
    self:setScale(0.85)
    self:setHitbox(8, 8, 13, 13)
    self.physics.direction = angle
    self.physics.speed = 5.2

    self.can_graze = true
    self.cyan_knife_destroyable = true
    self.destroy_on_hit = true
    self.tp = 0.25
    self.cyan_tp_pellets = 1
    self.age = 0
end

function KnightExplosionStar:update()
    self.age = self.age + DT
    self.physics.speed = 5.2 * math.max(0, 1 - self.age / 4)
    self.rotation = self.age * math.pi * 4 / 5
    if self.age > 1 then self.alpha = math.max(0, 1 - (self.age - 1) / 0.5) end
    if self.age >= 1.5 then self:remove() return end
    super.update(self)
end

return KnightExplosionStar
