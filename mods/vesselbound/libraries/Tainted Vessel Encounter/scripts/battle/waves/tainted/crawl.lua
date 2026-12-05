-- Lost hands crawl across the floor of the box from both sides. Jump-ish ones hop.
local CrawlWave, super = Class(Wave)

function CrawlWave:init()
    super.init(self)
    self.time = 7
end

function CrawlWave:onStart()
    for _, e in ipairs(self:getAttackers()) do pcall(function() e:setAnimation("attack") end) end
    local a = Game.battle.arena
    local side = 1
    self.timer:every(0.7, function()
        side = -side
        local x = side < 0 and a.right + 30 or a.left - 30
        local y = a.bottom - 14 - (love.math.random() < 0.35 and 40 or 0)
        self:spawnBullet("tainted/crawl", x, y, -side, love.math.random(3, 5), love.math.random() < 0.3)
    end)
end

function CrawlWave:onEnd()
    for _, e in ipairs(self:getAttackers()) do pcall(function() e:setAnimation("idle") end) end
end

return CrawlWave
