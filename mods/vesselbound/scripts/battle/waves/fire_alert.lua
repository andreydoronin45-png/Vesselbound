local Woah, super = Class(Wave)

function Woah:init()
    super.init(self)
    self.arena_width = 250
end
function Woah:onStart()
    self.time = -1
    self.arena = Game.battle.arena
    self.red = true
    self.attacks = 8 
    self.warns = {}
    
    local x1 = self.arena.width/3
    local x2 = (self.arena.width - self.arena.width/3)
    self.timer:every(.1,function()
        self.red = not self.red
    end)
    self.timer:everyInstant(.5,function()
        local pellet1 = self:spawnBulletTo(self.arena.mask, "firebullet", x1, self.arena.height + 10, math.rad(-90), 4)
        local pelle2 = self:spawnBulletTo(self.arena.mask, "firebullet", x2, -10, math.rad(90), 4)
    end)

    self.timer:every(2, function()

        local amount = 1
        if love.math.random() <= 1/3 then
            amount = 2
        end
        if self.attacks <= 0 then
            self:setFinished()
        end
        for _ = 1, amount do
            self.attacks = self.attacks - 1
            
            local tryagain = true
            local warn
            
            while tryagain do
                tryagain = false

                warn = TableUtils.pick({
                    {x = self.arena:getLeft()},
                    {x = self.arena:getLeft() + self.arena.width / 3},
                    {x = self.arena:getLeft() + self.arena.width * 2 / 3},
                })

                for _, v in ipairs(self.warns) do
                    if v.x == warn.x then
                        tryagain = true
                        break
                    end
                end
            end

            table.insert(self.warns, warn)
            Assets.playSound("alert", 1/amount)
            self.timer:after(1, function()
                local spacing = 10
                Assets.playSound("break2", 1/amount)
                for x = 0, self.arena.width / 3, spacing do
                    for y = 0, self.arena.height, spacing do
                        if love.math.random() < 0.4 then
                            self:spawnBulletTo(
                                self.arena.mask,
                                "firebullet",
                                warn.x + x - self.arena:getLeft(),
                                self.arena.height + 60 + y,
                                math.rad(-90),
                                MathUtils.random(8,16)
                            )
                        end
                    end
                end
                for i, v in ipairs(self.warns) do
                    if v.x == warn.x then
                        table.remove(self.warns,i)
                    end
                end
                
            end)
        end
    end)
    --[[
        self.warns = {
            {x = self.arena:getLeft()},
            {x = self.arena:getLeft() + self.arena.width/3},
            {x = self.arena:getLeft() + self.arena.width/3 + self.arena.width/3},
        }
    ]]
end

function Woah:draw()
    super.draw(self)
    if self.warns then
        love.graphics.setLineWidth(2)
        if self.red then
            love.graphics.setColor(1,0,0)
        else
            love.graphics.setColor(1,1,0)
        end
        for i, v in pairs(self.warns) do
            love.graphics.setFont(Assets.getFont("main"))
            love.graphics.print("!", v.x + (self.arena.width/3)/2 - 5,self.arena:getTop() + self.arena.height/2 - 20)
            love.graphics.rectangle("line", v.x, self.arena:getTop(), self.arena.width/3, self.arena.height)
        end
    end
end

return Woah