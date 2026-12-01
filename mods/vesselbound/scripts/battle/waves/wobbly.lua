local Wobbly, super = Class(Wave)

function Wobbly:onStart()
    self.time = 10
    self.arena = Game.battle.arena
    self.soul = Game.battle.soul

    local x1,x2 = 100,self.arena.width-100
    local y1,y2 = 100,self.arena.height-100

    self.timer:everyInstant(1,function()
        local wobbly = WobblyThing()
        wobbly:setScale(2,0)
        local rnd = MathUtils.random()
        self.side = MathUtils.wrap((self.side or 0) + 1,1,3)
        local side = self.side
        if rnd < 1/2 and side == 1 then
            self:spawnObjectTo(self.arena,wobbly,MathUtils.random(x1,x2),0)
        elseif rnd < 1 and side == 1 then
            self:spawnObjectTo(self.arena,wobbly,MathUtils.random(x1,x2),self.arena.height)
            wobbly.rotation = math.rad(180)
        elseif rnd < 1/2 and side == 2 then
            self:spawnObjectTo(self.arena,wobbly,0,MathUtils.random(y1,y2))
            wobbly.rotation = math.rad(-90)
        elseif rnd < 1 and side == 2 then
            self:spawnObjectTo(self.arena,wobbly,self.arena.width,MathUtils.random(y1,y2))
            wobbly.rotation = math.rad(90)
        end
        
        self.timer:script(function(wait)
            self.timer:tween(1/4,wobbly,{scale_y = 2},"out-quad")
            wait(1)
            Assets.playSound("wobbler", 1, 0.8 + MathUtils.random(0.3))
            local x,y = wobbly.width/2,15

            local offset = math.rad(MathUtils.random(-10,10))
            
            for i = 1,3 do
                local bullet = self:spawnBulletTo(wobbly,"smallbullet", x, y, 0, 0)
            
                local sx, sy = bullet:getScreenPos()
                local angle = MathUtils.angle(sx,sy,self.soul.x,self.soul.y)
                bullet:setParent(self)
                bullet:setScreenPos(sx, sy)
                bullet.physics.direction = angle + ((i-2) * math.rad(20)) + offset
                bullet.physics.speed = 8
            end
            self.timer:tween(1/4,wobbly,{scale_y = 0},"in-quad",function()
                wobbly:remove()
            end)
        end)

        
    end)
    
end

function Wobbly:update()
    -- Code here gets called every frame

    super.update(self)
end

return Wobbly