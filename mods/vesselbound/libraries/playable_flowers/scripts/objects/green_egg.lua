---@class GreenEgg : Sprite
---@overload fun(...) : GreenEgg
local GreenEgg, super = Class(Sprite)

function GreenEgg:init(red, x, y, tx, ty, after)
    super.init(self, "effects/green/green_egg", x, y)

    self:setOrigin(0.5, 0.5)
    self:setScale(2)

    self:play(1/10, true)

    self.target_x = tx
    self.target_y = ty
    self.phase = "rise"
    self.after_func = after

    self.rotation = 0
    self.physics.speed = 16
    self.physics.friction = 0.33
    self.physics.direction = -math.pi / 2
    self.physics.match_rotation = false

    self.landed = false

end


function GreenEgg:update()
    if self.phase == "rise" and self.y + 35 < 0 then --fly above screen
        self.phase = "align"
        self.physics.friction = 0
        self.physics.speed = 90 -- re-allign quickly
        

    else if self.phase =="rise" and self.physics.speed <= 1 then --just in case
        self.physics.speed = self.physics.speed + 1
    end
end

    if self.phase == "align" then
        local distance_x = self.target_x - self.x
        if math.abs(distance_x) <= self.physics.speed then
            self:setPosition(self.target_x, self.y)
            self.phase = "fall"
            self.physics.direction = math.pi / 2
            self.physics.speed = 16
            
        else
            self.physics.direction = distance_x > 0 and 0 or math.pi
        end
    elseif self.phase == "fall" and Utils.dist(self.x, self.y, self.target_x, self.target_y) <=25 then
        self.landed = true
        if self.after_func then
            self.after_func(self)
            self.after_func = nil
        end

        self:remove()
        return
    end

    super.update(self)
end

return GreenEgg