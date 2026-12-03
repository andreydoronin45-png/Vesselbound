local Shard, super = Class(Bullet)

function Shard:init(x, y, dir, speed)
    
    super.init(self, x, y, "bullets/shard/shard")

    self.sprite.frame = MathUtils.randomInt(1,5)

    
    self.physics.direction = dir
    
    self.physics.speed = speed
end

function Shard:update()
    

    super.update(self)
end

return Shard