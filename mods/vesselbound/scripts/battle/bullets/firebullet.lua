local FireBullet, super = Class(Bullet)

function FireBullet:init(x, y, dir, speed)
    -- Last argument = sprite path
    super.init(self, x, y, "bullets/firebullet/fire")
    self:setScale(1,1)
    self.sprite.anim_speed = 2
    -- Move the bullet in dir radians (0 = right, pi = left, clockwise rotation)
    
    self.physics.direction = dir
    -- Speed the bullet moves (pixels per frame at 30FPS)
    self.physics.speed = speed

    self.collider.y = self.collider.y + 2
end

function FireBullet:onDamage(soul)
    if not self.disabled then
        super.onDamage(self,soul)
    end
    
end

function FireBullet:update()
    -- For more complicated bullet behaviours, code here gets called every update

    super.update(self)
end

return FireBullet