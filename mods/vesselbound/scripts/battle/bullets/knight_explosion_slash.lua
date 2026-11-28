

local ExplosionSlash, super = Class(Bullet)

function ExplosionSlash:init(x, y)
    super.init(self, x, y, "bullets/explosion_warm_slash_1")
    self:setHitbox(12, 0, 3, 198)
    self:setSprite("bullets/explosion_warm_slash", 0.1, false)
    self.can_graze = true
    self.damage = 80
    self.tp = 0.35
    self.inv_frames = 6 
    self.destroy_on_hit = false
end

return ExplosionSlash
