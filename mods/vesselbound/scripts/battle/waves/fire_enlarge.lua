local Enlarge, super = Class(Wave)

function Enlarge:init()
    super.init(self)
    self.soul_offset_y = 50
end

function Enlarge:onStart()
    self.time = 10
    self.arena = Game.battle.arena
    self.fireCount = 6

    self.fires = {}

    self.timer:everyInstant(1,function()
        local counter = (MathUtils.random() > 0.5)
        local rotatespeed = MathUtils.random(0,2)

        for i = 1, self.fireCount do
            local angle = (math.pi * 2 / self.fireCount) * i
            local x = self.arena.x
            local y = self.arena.y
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
            fire.radius = 0
            fire.remove_offscreen = true

            table.insert(self.fires,fire)
        end
    end)
    
end

function Enlarge:update()
    for i, v in pairs(self.fires) do

        v.radius = v.radius + (DTMULT)
        v.angle = v.angle + (math.rad(DTMULT) * (v.counter and 1 or -1)) * v.rotatespeed
        v.x = self.arena.x + math.sin(v.angle) * v.radius
        v.y = self.arena.y + math.cos(v.angle) * v.radius

        if v.radius <= 30 then
            v.can_graze = false
        else
            v.can_graze = true
        end
    end
    super.update(self)
end

return Enlarge