local KnightExplosionStar, super = Class(Bullet)

function KnightExplosionStar:init(x, y, angle, lifetime)
    super.init(self, x, y, "bullets/explosion_star")
    self:setOrigin(0.5, 0.5)
    self:setScale(0.85)
    self:setHitbox(8, 8, 13, 13)
    self.physics.direction = angle
    self.physics.speed = 5.2

    self.can_graze = true
    self.cyan_knife_destroyable = false
    self.destroy_on_hit = true
    self.tp = 0.25
    self.cyan_tp_pellets = 1
    self.age = 0
    self.lifetime = lifetime or 1.5
    self.spawn_x, self.spawn_y = x, y
end

function KnightExplosionStar:canGraze()
    if self.grazed or self.age < 0.18 then return false end
    local px, py = self.x - self.spawn_x, self.y - self.spawn_y
    return px * px + py * py >= 34 * 34
end

function KnightExplosionStar:update()
    self.age = self.age + DT
    self.physics.speed = 5.2 * math.max(0, 1 - self.age / 4)
    self.rotation = self.age * math.pi * 4 / 5
    if self.age > self.lifetime - 0.5 then self.alpha = math.max(0, (self.lifetime - self.age) / 0.5) end
    if self.age >= self.lifetime then self:remove() return end
    super.update(self)
    local dx, dy = self.x - self.spawn_x, self.y - self.spawn_y
    self.cyan_knife_destroyable = self.age >= 0.18 and dx * dx + dy * dy >= 20 * 20
end

return KnightExplosionStar
