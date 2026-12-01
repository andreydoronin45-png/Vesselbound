local Vortex, super = Class(Wave)

function Vortex:init()
    super.init(self)
    self.arena_width = 240
    self.arena_height = 200
end

function Vortex:onStart()
    self.time = 8
    self.points = {
        {x=0,y=0},
        {x=SCREEN_WIDTH,y=SCREEN_HEIGHT}
    }
    
    self.fireCount = 16
    local off = math.rad(MathUtils.random(0,360))
    self.timer:everyInstant(3/4,function()
        local offset = off
        for _, point in pairs(self.points) do
            for i = 1, self.fireCount do
                local fire = self:spawnBullet(
                    "firebullet",
                    point.x,
                    point.y
                )
                --fire.remove_offscreen = false
                fire:setScale(2,2)
                local dir = math.rad((360/self.fireCount) * i) + offset
                

                fire.physics.direction = dir
                fire.physics.speed = 4.5
                
            end
            offset = offset + math.rad(60)
        end
    end)
end

function Vortex:update()
    -- Code here gets called every frame
    self.points[1].x = self.points[1].x + DTMULT * 3
    self.points[2].x= self.points[2].x - DTMULT * 3
    super.update(self)
end

return Vortex