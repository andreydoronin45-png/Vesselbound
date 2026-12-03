local KnightFriendStar, super = Class(Bullet)

function KnightFriendStar:init(x, y, angle)
    super.init(self, x, y, "bullets/explosion_star")
    self:setScale(0.85)
    self:setHitbox(8, 8, 13, 13)
    self.physics.direction = angle
    self.physics.speed = 8
    self.cyan_knife_destroyable = false
    self.destroy_on_hit = true
    self.can_graze = true
    self.tp = 0.25
    self.cyan_tp_pellets = 1
    self.age = 0
    self.spawn_x, self.spawn_y = x, y
end

function KnightFriendStar:canGraze()
    if self.grazed or self.age < 0.18 then return false end
    local dx, dy = self.x - self.spawn_x, self.y - self.spawn_y
    return dx * dx + dy * dy >= 34 * 34
end

function KnightFriendStar:update()
    self.age = self.age + DT
    self.rotation = self.age * math.pi * 3
    if self.age > 1.1 then
        self.alpha = math.max(0, 1 - (self.age - 1.1) / 0.55)
    end
    if self.age >= 1.65 then self:remove() return end
    super.update(self)
    local dx, dy = self.x - self.spawn_x, self.y - self.spawn_y
    self.cyan_knife_destroyable = self.age >= 0.18 and dx * dx + dy * dy >= 20 * 20
end

return KnightFriendStar
