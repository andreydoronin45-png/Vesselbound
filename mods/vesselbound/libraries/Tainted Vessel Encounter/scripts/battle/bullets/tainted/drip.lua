-- A drop of goo from its hair: stretches as it falls, splats on the floor of the box.
local Drip, super = Class(Bullet)

function Drip:init(x, y, speed)
    super.init(self, x, y, "bullets/tainted/drop_1")
    self:setScale(2, 2)
    self.physics.speed_y = speed or 1
    self.physics.gravity = 0.25
    self.physics.gravity_direction = math.pi / 2
    self.t = 0
end

function Drip:update()
    super.update(self)
    self.t = self.t + DT
    if self.splat then
        self.splat_t = self.splat_t + DT
        if self.splat_t > 0.12 and not self.splat2 then self.splat2 = true; self:setSprite("bullets/tainted/splat_2") end
        if self.splat_t > 0.35 then self:remove() end
        return
    end
    local f = self.physics.speed_y < 4 and 1 or self.physics.speed_y < 7 and 2 or 3
    if f ~= self.f then self.f = f; self:setSprite("bullets/tainted/drop_" .. f) end
    local a = Game.battle.arena
    if self.y >= a.bottom - 6 then
        self.splat = true; self.splat_t = 0
        self.physics.speed_y = 0; self.physics.gravity = 0
        self.y = a.bottom - 4
        self.collidable = false
        self:setSprite("bullets/tainted/splat_1")
    end
end

return Drip
