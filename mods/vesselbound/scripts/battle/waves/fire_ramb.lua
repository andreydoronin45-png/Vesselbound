local Ramb, super = Class(Wave)

function Ramb:onStart()
    self.time = 7
    self.arena = Game.battle.arena
    self.soul  = Game.battle.soul

    local odd = 1

    self.timer:everyInstant(1, function()
        Assets.playSound("noise")
        odd = odd + 1

        local speedtime = 2
        local starttime = MathUtils.random(0.1, 0.5)

        local vertical = (odd % 2 == 0)

        local axis      = vertical and "y" or "x"
        local otherAxis = vertical and "x" or "y"

        local fixed     = vertical and self.soul.x or self.soul.y
        local arenaPos  = vertical and self.arena.y or self.arena.x

        local fire1 = self:spawnBullet(
            "firebullet",
            vertical and fixed or arenaPos + 100,
            vertical and arenaPos + 100 or fixed
        )

        local fire2 = self:spawnBullet(
            "firebullet",
            vertical and fixed or arenaPos - 100,
            vertical and arenaPos - 100 or fixed
        )

        fire1.destroy_on_hit = false
        fire2.destroy_on_hit = false
        fire1:setScale(2, 2)
        fire2:setScale(2, 2)

        self.timer:script(function(wait)
            wait(starttime)

            while self.arena do
                self.timer:tween(speedtime, fire1, {[axis] = arenaPos - 100}, "in-out-quad")
                self.timer:tween(speedtime, fire2, {[axis] = arenaPos + 100}, "in-out-quad")
                wait(speedtime)

                self.timer:tween(speedtime, fire1, {[axis] = arenaPos + 100}, "in-out-quad")
                self.timer:tween(speedtime, fire2, {[axis] = arenaPos - 100}, "in-out-quad")
                wait(speedtime)
            end
        end)
    end)
end

return Ramb