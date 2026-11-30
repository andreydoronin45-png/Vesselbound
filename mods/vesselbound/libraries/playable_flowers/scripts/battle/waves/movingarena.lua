local MovingArena, super = Class(Wave)

function MovingArena:init()
    super.init(self)

    
    self.siner = 0
end

function MovingArena:onStart()
    
    local arena = Game.battle.arena

    
    self:spawnBulletTo(Game.battle.arena, "arenahazard", arena.width / 2, 0, math.rad(0))

    
    self:spawnBulletTo(Game.battle.arena, "arenahazard", arena.width / 2, arena.height, math.rad(180))

    
    self.arena_start_x = arena.x
    self.arena_start_y = arena.y
end

function MovingArena:update()
    
    self.siner = self.siner + DT

    
    local offset = math.sin(self.siner * 1.5) * 60

    
    Game.battle.arena:setPosition(self.arena_start_x, self.arena_start_y + offset)

    super.update(self)
end

return MovingArena
