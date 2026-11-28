---@class ArenaHazard : Bullet
local ArenaHazard, super = Class(Bullet)

---@param x number # The X position of the bullet
---@param y number # The Y position of the bullet
---@param rot number # The rotation (in radians) of the bullet
function ArenaHazard:init(x, y, rot)

    super.init(self, x, y, "bullets/arenahazard")


    self:setOrigin(0.5, 0)


    self:setHitbox(0, 0, self.width, 8)


    self.rotation = rot


    self.destroy_on_hit = false
end

function ArenaHazard:update()


    super.update(self)
end

return ArenaHazard
