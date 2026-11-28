---@class AquaCircle : Sprite
---@overload fun(...) : AquaCircle
local AquaCircle, super = Class(Sprite)


function AquaCircle:init(red, x, y, after)
    super.init(self,"player/aqua/soul_aura", x, y)
   
    self:setOrigin(0.5, 0.5)
    self.scale_x = 0
    self.scale_y = 0
    self.target_scale = 0
    self.layer = BATTLE_LAYERS["soul"]
end

function AquaCircle:grow(size)
    self.target_scale = size or 2
end

function AquaCircle:shrink()
    self.target_scale = 0
end

function AquaCircle:update()
    local step = 0.3 * DTMULT
    if self.scale_x < self.target_scale then
        self.scale_x = math.min(self.scale_x + step, self.target_scale)
    elseif self.scale_x > self.target_scale then
        self.scale_x = math.max(self.scale_x - step, self.target_scale)
    end
    self.scale_y = self.scale_x

    super.update(self)
end

return AquaCircle