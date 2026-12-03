local Tear, super = Class(Bullet)

function Tear:init(x, y, dir, speed)
    
    super.init(self, x, y, "bullets/tear/tear")

    
    self.physics.direction = dir
    
    self.physics.speed = speed
end

function Tear:update()
    

    super.update(self)
end

return Tear