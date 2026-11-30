local Aiming, super = Class(Wave)

function Aiming:onStart()
    
    self.timer:every(1 / 2, function()
        
        local attackers = self:getAttackers()

        
        for _, attacker in ipairs(attackers) do

            
            local x, y = attacker:getRelativePos(attacker.width / 2, attacker.height / 2)

            
            local angle = MathUtils.angle(x, y, Game.battle.soul.x, Game.battle.soul.y)

            
            self:spawnBullet("smallbullet", x, y, angle, 8)
        end
    end)
end

function Aiming:update()
    

    super.update(self)
end

return Aiming
