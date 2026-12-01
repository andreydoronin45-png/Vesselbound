local Closing, super = Class(Wave)

function Closing:onStart()
    self.time = 10
    self.arena = Game.battle.arena
    self.fireCount = 30
    self.openCount = 20
    self.radius = 300
    self.fires = {}

    self.timer:everyInstant(1,function()
        local gapSize = math.rad(60) -- opening size
        local gapAngle = MathUtils.random(0, math.pi * 2)
        local counter = (MathUtils.random() > 0.5)
        local rotatespeed = MathUtils.random(0,4)

        for i = 1, self.fireCount do
            local angle = (math.pi * 2 / self.fireCount) * i
            local diff = math.abs((angle - gapAngle + math.pi) % (math.pi * 2) - math.pi)

            if diff < gapSize / 2 then
                goto continue
            end

            local x = self.arena.x + math.sin(angle) * self.radius
            local y = self.arena.y + math.cos(angle) * self.radius
            local fire = self:spawnBullet(
                "firebullet",
                x,
                y
                --MathUtils.angle(x,y,self.arena.x,self.arena.y),
                --6
            )
            fire.rotatespeed = rotatespeed
            fire.angle = angle
            fire.counter = counter
            fire.radius = self.radius
            fire.remove_offscreen = false

            table.insert(self.fires,fire)

            ::continue::
        end
    end)
end

function Closing:update()
    
    for i, v in pairs(self.fires) do
        if v.radius <= 1 then
            v:remove()

        else
            v.radius = v.radius - (DTMULT*6)
            v.angle = v.angle + (math.rad(DTMULT) * (v.counter and 1 or -1)) * v.rotatespeed
            v.x = self.arena.x + math.sin(v.angle) * v.radius
            v.y = self.arena.y + math.cos(v.angle) * v.radius
        end

        if v.radius <= 30 then
            v.can_graze = false
        end
    end
    super.update(self)
end

return Closing