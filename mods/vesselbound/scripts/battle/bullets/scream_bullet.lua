local ScreamBullet, super = Class(Bullet)

function ScreamBullet:init(x, y, angle, speed)
    super.init(self, x, y, "bullets/scream")
    
    self.rotation = angle
    self.physics.speed = speed
    self.physics.match_rotation = true
end

function ScreamBullet:update()
    super.update(self)
end

return ScreamBullet
