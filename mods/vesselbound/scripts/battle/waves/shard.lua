local Shard, super = Class(Wave)

function Shard:onStart()
    self.time = 12
    self.arena = Game.battle.arena
    self.soul = Game.battle.soul

    self.shardCount = 8

    self.bombs = {}

    self.count = 1

    

    self.timer:everyInstant(1,function()
        local bullet1 = self:spawnBulletTo(self.arena.mask,"firebullet", -10,5,0, 2)
        local bullet2 = self:spawnBulletTo(self.arena.mask,"firebullet", self.arena.width+10,self.arena.height-6,math.rad(180),2)

        self.timer:after(3,function()
            bullet1:remove()
            bullet2:remove()
        end)
    end)

    self.timer:everyInstant(2,function()
        
        for i = 1, MathUtils.clamp(self.count,1,6) do
            
            local name =  TableUtils.pick({"kris","susie","ralsei"})
            local bomb = Sprite("bullets/shard/".. name.. "_1")
            bomb:setOrigin(.5,.5)
            bomb:setScale(2,2)

            self.odd = (self.odd or MathUtils.randomInt(0,3)) + 1

            local x,y = 
            --TableUtils.pick({self.arena:getLeft() - MathUtils.random(50,120),self.arena:getRight() + MathUtils.random(50,120)}),
            self.odd % 2 == 0 and self.arena:getLeft() - MathUtils.random(50,120) or self.arena:getRight() + MathUtils.random(50,120),
            MathUtils.random(self.arena:getTop()-40,self.arena:getBottom()+40)
            bomb.siner = 0
            bomb.ysin = MathUtils.random() * 30
            bomb.ogY = y
            bomb.alpha = 0
            
            self:spawnObject(bomb,x,y)
            
            self.timer:tween(1/2,bomb,{alpha = 1})
            table.insert(self.bombs, bomb)

            self.timer:script(function(wait)
                wait(1)
                Assets.playSound("break1",6/self.count)
                bomb:setSprite("bullets/shard/".. name.. "_2")
                bomb:shake()
                bomb:flash()
                wait(1)
                Assets.playSound("break2",6/self.count)
                bomb:remove()

                for a = 1, self.shardCount do
                    local baseAngle = math.rad((360 / self.shardCount) * (a - 1))
                    local offset = math.rad(180 / self.shardCount)

                    local bullet1 = self:spawnBullet("shard", x, y, baseAngle, 4)
                    local bullet2 = self:spawnBullet("shard", x, y, baseAngle + offset, 2)

                    
                end
            end)
        end
        self.count = self.count*2
    end,4)
end

function Shard:update()
    for i, v in pairs(self.bombs) do
        v.ysin = (math.cos(v.siner / 12) * 4) * 2
        v.siner = v.siner + DTMULT

        v.y = v.ogY + v.ysin
    end
    super.update(self)
end

return Shard