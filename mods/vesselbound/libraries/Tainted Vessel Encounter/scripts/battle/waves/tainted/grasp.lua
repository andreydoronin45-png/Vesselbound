-- Hands appear around the box, twitch, then lunge. Get caught and you have to mash Z.
local Grasp, super = Class(Wave)

function Grasp:init()
    super.init(self)
    self.time = 7
    self.grab = nil
end

function Grasp:onStart()
    for _, e in ipairs(self:getAttackers()) do pcall(function() e:setAnimation("attack") end) end
    local a = Game.battle.arena
    self.timer:every(0.7, function()
        if self.grab then return end      -- no new hands while you're held
        local ang = love.math.random() * math.pi * 2
        local r = 120
        self:spawnBullet("tainted/hand", a.x + math.cos(ang) * r, a.y + math.sin(ang) * r * 0.8, 0.55, 8)
    end)
end

function Grasp:update()
    super.update(self)
    -- don't let the wave end while you're grabbed
    if self.grab and Game.battle.wave_timer and Game.battle.wave_length and Game.battle.wave_timer > Game.battle.wave_length - 0.5 then
        Game.battle.wave_timer = Game.battle.wave_length - 0.5
    end
end

function Grasp:onEnd()
    for _, e in ipairs(self:getAttackers()) do pcall(function() e:setAnimation("idle") end) end
    if self.grab then self.grab:release(false) end
    if super.onEnd then super.onEnd(self) end
end

return Grasp
