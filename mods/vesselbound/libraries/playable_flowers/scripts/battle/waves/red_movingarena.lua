local RedMovingArena, super = Class(Wave)

function RedMovingArena:init()
    super.init(self)

    
    self.siner = 0
end

function RedMovingArena:onStart()
    
    local arena = Game.battle.arena

    
    self:spawnBulletTo(Game.battle.arena, "arenahazard", arena.width / 2, 0, math.rad(0))
    
    self:spawnBulletTo(Game.battle.arena, "arenahazard", arena.width / 2, arena.height, math.rad(180))

    
    self.arena_start_x = arena.x
    self.arena_start_y = arena.y
    local red_dummy = self:getAttackers("red_dummy")[1]
    
    self.timer:every(1.5, function()
        
        local x = SCREEN_WIDTH + 20
        
        local y = Game.battle.soul.y
        local angle = MathUtils.angle(x, y, Game.battle.soul.x, Game.battle.soul.y)
        red_dummy:alert()
    
        self.timer:after(0.5, function() 
            self:spawnBullet("smallbullet", x, y, angle, 50)
            
        end)
        
    end)

    end

function RedMovingArena:update()
    
    self.siner = self.siner + DT

    
    local offset = math.sin(self.siner * 1.5) * 60

    
    Game.battle.arena:setPosition(self.arena_start_x, self.arena_start_y + offset)

    super.update(self)
end

return RedMovingArena
