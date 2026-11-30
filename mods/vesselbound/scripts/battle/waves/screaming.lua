local Screaming, super = Class(Wave)

function Screaming:onStart()
    self.time = 8

    self.timer:every(0.9, function()
        Assets.playSound("snd_spawn_attack")
        Game.battle.camera:shake(4, 4, 0.85, 0)

        self.timer:script(function(wait)
            local attackers = self:getAttackers()

            for _, attacker in ipairs(attackers) do
                attacker:setAnimation("screaming")
            end

            for i = 1, 6 do
                for _, attacker in ipairs(attackers) do
                    local x, y = attacker:getRelativePos(attacker.width / 2 + 8, attacker.height / 2 + 4, Game.battle)
                    local angle = Utils.angle(x, y, Game.battle.soul.x, Game.battle.soul.y)
                    
                    local bullet = self:spawnBullet("scream_bullet", x, y, angle, 17)
                    bullet.rotation = angle
                end

                wait(0.05)
            end

            for _, attacker in ipairs(attackers) do
                attacker:resetSprite()
            end
        end)
    end)
end

function Screaming:onEnd()
    for _, attacker in ipairs(self:getAttackers()) do
        attacker:resetSprite()
    end
    super.onEnd(self)
end

function Screaming:update()
    super.update(self)
end

return Screaming
