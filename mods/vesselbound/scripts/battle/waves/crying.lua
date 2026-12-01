local Crying, super = Class(Wave)

function Crying:init()
    super.init(self)
    self:setArenaOffset(0,100)

    self.tears1 = {}
    self.tears2 = {}
    self.arena_width = 200
    self.arena_height = 150
    self.delta = 0
end

function Crying:onStart()
    self.time = 10
    self.arena = Game.battle.arena
    self.soul = Game.battle.soul
    self.crybaby = self:spawnObject(CryBaby(),self.arena.x,self.arena.y - 150)
    self.crybaby:setScale(1,0)
    local ogY = self.crybaby.y
    local voicePitch = 1

    self.timer:everyInstant(1,function()
        local bullet1 = self:spawnBulletTo(self.arena.mask,"firebullet", 10,self.arena.height+10,math.rad(-90), 2)
        local bullet2 = self:spawnBulletTo(self.arena.mask,"firebullet", self.arena.width-10,-10,math.rad(90),2)

        self.timer:after(3,function()
            bullet1:remove()
            bullet2:remove()
        end)
    end)

    self.timer:script(function(wait)
        
        self.timer:tween(.2,self.crybaby,{scale_y = 1}, "out-back")
        Assets.playSound("bluh")
        wait(.2)
        
        wait(1)
        
        while true do

            wait(.2)
            self.timer:tween(.2,self.crybaby.mouth,{scale_y = .9}, "in-out-quad")
            local function Tear(xOffset, tbl)
                
                local tear = self:spawnBullet("tear",self.crybaby.x + (xOffset or 0),self.crybaby.y-10,math.rad(90)+math.rad(MathUtils.random(-45,45)),4)
                tear:setScale(1,1)
                tear.remove_offscreen = false
                if tbl then
                    table.insert(tbl,tear)
                end
            end
            
            
                self.tearIndex = (self.tearIndex or MathUtils.randomInt(0,3)) + 1
                if self.tearIndex % 2 == 0 then
                    Tear(-40,self.tears1)
                
                else
                    Tear(40,self.tears1)
                end
            
            --Tear(-40,self.tears1)
            --Tear(40,self.tears2)
            for i = 1,3 do
                Assets.playSound("voice/ralsei",1,voicePitch)
                Assets.playSound("voice/ralsei",0+(voicePitch/4),voicePitch/2)
            end
            voicePitch = MathUtils.clamp(voicePitch - .02,.1,1)
            self.timer:tween(.2,self.crybaby,{y = ogY - 10}, "in-out-quad")
            wait(.2)
            self.timer:tween(.2,self.crybaby.mouth,{scale_y = 1}, "in-out-quad")
            self.timer:tween(.2,self.crybaby,{y = ogY}, "in-out-quad")
        end
    end)
end

function Crying:update()
    super.update(self)
    self.delta = DT * 144
    local function normalizeAngle(a)
        return (a + math.pi) % (math.pi * 2) - math.pi
    end

    local function pointSlightlyToward(tear, targetX, targetY)
        local turnSpeed = 0.025 * self.delta

        local targetDir = MathUtils.angle(tear.x, tear.y, targetX, targetY)
        local currentDir = tear.physics.direction

        -- shortest angular difference
        local diff = normalizeAngle(targetDir - currentDir)

        -- move slightly toward target direction
        tear.physics.direction = currentDir + diff * turnSpeed
        tear.rotation = tear.physics.direction + math.rad(180)
    end



    
    

    local function TearFollow(i, tear,tbl)
        if tear:isRemoved() then
            table.remove(tbl, i)
            return
        end

        if i == 1 then
            pointSlightlyToward(tear,self.soul.x,self.soul.y)
        else
            local prev = tbl[i - 1]
            if prev and not prev:isRemoved() then
                pointSlightlyToward(tear,prev.x,prev.y)
            end
        end
    end

    if self.soul then
        for i = #self.tears1, 1, -1 do
            local tear = self.tears1[i]
            TearFollow(i, tear, self.tears1)
        end
        for i = #self.tears2, 1, -1 do
            local tear = self.tears2[i]
            TearFollow(i, tear,self.tears2)
        end
    end
end


return Crying