---@class SmallBullet : Bullet
local SmallBullet, super = Class(Bullet)

---@param x number # The X position of the bullet
---@param y number # The Y position of the bullet
---@param dir number # The dir (in radians) of the bullet
---@param speed number # The speed the bullet will move at in the specified direction
function SmallBullet:init(x, y, dir, speed)

    super.init(self, x, y, "bullets/smallbullet")


    self.physics.direction = dir

    self.physics.speed = speed
end

function SmallBullet:update()


    super.update(self)
end

return SmallBullet
