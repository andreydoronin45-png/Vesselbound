-- Its hair drips: drops stretch as they fall and splat. Every so often a whole curtain drops.
local DripWave, super = Class(Wave)

function DripWave:init() super.init(self); self.time = 7 end

function DripWave:onStart()
    for _, e in ipairs(self:getAttackers()) do pcall(function() e:setAnimation("attack") end) end
    local a = Game.battle.arena
    self.timer:every(0.2, function()
        self:spawnBullet("tainted/drip", love.math.random(a.left + 6, a.right - 6), a.top - 20, 1)
    end)
    self.timer:every(1.6, function()
        local gap = love.math.random(1, 6)
        for i = 1, 7 do
            if i ~= gap and i ~= gap + 1 then
                self:spawnBullet("tainted/drip", a.left + (i - 0.5) * (a.width / 7), a.top - 30, 2)
            end
        end
    end)
end

function DripWave:onEnd()
    for _, e in ipairs(self:getAttackers()) do pcall(function() e:setAnimation("idle") end) end
end

return DripWave
