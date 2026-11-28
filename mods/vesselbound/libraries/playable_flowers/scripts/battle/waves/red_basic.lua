local RedBasic, super = Class(Wave)

function RedBasic:onStart()
    local arena_x = 142
    local arena_y = 142
    Wave:setArenaSize(arena_x *0.9, arena_y * 0.6)
    -- Every 0.33 seconds...
    self.timer:every(1/3, function()
        -- Our X position is offscreen, to the right
        local x = SCREEN_WIDTH + 20
        -- Get a random Y position between the top and the bottom of the arena
        local y = MathUtils.random(Game.battle.arena.top, Game.battle.arena.bottom)

        -- Spawn smallbullet going left with speed 8 (see scripts/battle/bullets/smallbullet.lua)
        local bullet = self:spawnBullet("smallbullet", x, y, math.rad(180), 10)

        -- Dont remove the bullet offscreen, because we spawn it offscreen
        bullet.remove_offscreen = false
    end)

    -- harder bullets: every 0.5 seconds, a bullet spawns from up right corner to the area)
    self.timer:every(0.9, function()
        local x = Game.battle.arena.right + 190
        local y = MathUtils.random(Game.battle.arena.top *2 , Game.battle.arena.height)
        local angle = MathUtils.angle(x, y, Game.battle.soul.x, Game.battle.soul.y)
        
        local bullet2 = self:spawnBullet("smallbullet", x, y, angle, 10)
    end)
end

function RedBasic:update()
    -- Code here gets called every frame

    super.update(self)
end

function RedBasic:onEnd()
    Wave:setArenaSize(142, 142)

    super.onEnd(self)
end

return RedBasic
