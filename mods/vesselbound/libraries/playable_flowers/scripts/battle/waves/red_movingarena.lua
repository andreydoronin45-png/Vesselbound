local RedMovingArena, super = Class(Wave)

function RedMovingArena:init()
    super.init(self)

    -- Initialize timer
    self.siner = 0
end

function RedMovingArena:onStart()
    -- Get the arena object
    local arena = Game.battle.arena

    -- Spawn spikes on top of arena
    self:spawnBulletTo(Game.battle.arena, "arenahazard", arena.width / 2, 0, math.rad(0))
    -- Spawn spikes on bottom of arena (rotated 180 degrees)
    self:spawnBulletTo(Game.battle.arena, "arenahazard", arena.width / 2, arena.height, math.rad(180))

    -- Store starting arena position
    self.arena_start_x = arena.x
    self.arena_start_y = arena.y
    local red_dummy = self:getAttackers("red_dummy")[1]
    -- Every 0.33 seconds...
    self.timer:every(1.5, function()
        -- Our X position is offscreen, to the right
        local x = SCREEN_WIDTH + 20
        -- Get a random Y position between the top and the bottom of the arena
        local y = Game.battle.soul.y
        local angle = MathUtils.angle(x, y, Game.battle.soul.x, Game.battle.soul.y)
        red_dummy:alert()
    
        self.timer:after(0.5, function() -- after the alert, spawn the bullet
            self:spawnBullet("smallbullet", x, y, angle, 50)
            
        end)
        
    end)

    end

function RedMovingArena:update()
    -- Increment timer for arena movement
    self.siner = self.siner + DT

    -- Calculate the arena Y offset
    local offset = math.sin(self.siner * 1.5) * 60

    -- Move the arena
    Game.battle.arena:setPosition(self.arena_start_x, self.arena_start_y + offset)

    super.update(self)
end

return RedMovingArena
