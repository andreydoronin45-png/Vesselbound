-- It flicks globs of goo off its raised hand. They arc over and rain into the box.
local Flick, super = Class(Wave)

function Flick:init() super.init(self); self.time = 7 end

function Flick:onStart()
    for _, e in ipairs(self:getAttackers()) do pcall(function() e:setAnimation("attack") end) end
    self.timer:every(0.6, function()
        for _, e in ipairs(self:getAttackers()) do
            local x, y = e:getRelativePos(e.width * 0.35, 4)
            local soul = Game.battle.soul
            for k = -1, 1 do
                local ang = MathUtils.angle(x, y, soul.x, soul.y - 60) + k * 0.18
                self:spawnBullet("tainted/goo", x, y, ang, 9 + love.math.random() * 2)
            end
        end
    end)
end

function Flick:onEnd()
    for _, e in ipairs(self:getAttackers()) do pcall(function() e:setAnimation("idle") end) end
end

return Flick
