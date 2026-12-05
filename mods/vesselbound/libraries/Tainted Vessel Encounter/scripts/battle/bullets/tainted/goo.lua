-- A spinning glob of goo flicked off its hand. Arcs through the air.
local Goo, super = Class(Bullet)

function Goo:init(x, y, dir, speed)
    super.init(self, x, y, "bullets/tainted/goo_1")
    self:setScale(2, 2)
    self.physics.direction = dir
    self.physics.speed = speed
    self.physics.gravity = 0.18
    self.physics.gravity_direction = math.pi / 2
    self.t = 0
end

function Goo:update()
    super.update(self)
    self.t = self.t + DT
    local f = math.floor(self.t / 0.06) % 4 + 1
    if f ~= self.f then self.f = f; self:setSprite("bullets/tainted/goo_" .. f) end
end

return Goo
