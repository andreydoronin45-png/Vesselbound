local SpawnTest, super = Class(Wave)
function SpawnTest:init()
    super.init(self)
    self.time = 30
end


function SpawnTest:onStart()
        Game.battle.soul.toggle = true



    self:spawnBullet("darkshape_big", 200, 100)



end

return SpawnTest
