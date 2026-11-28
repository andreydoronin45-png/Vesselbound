--- Called every frame from within [`Soul:update()`](lua://Soul.update) if the soul is able to move. \
--- Movement for the soul based on player input should be controlled within this method.
---@class AquaSoul : Soul
---@param has_used_slow_mode
---@param slow_mode boolean
---@param slow_duration number
---@param slow_mode_speed number
---@param charge_timer number
---@param aqua_circle AquaCircle
---@param aura_circle_exists boolean
---@param aqua_circle_size number
---@param old_graze_size number
local AquaSoul, super = Class(Soul)

function AquaSoul:init(x, y, color)
    super.init(self, x, y, color)
    self.color = ColorUtils.hexToRGB("#00FFFF")
    self.slow_mode_speed = 0.75
    self.sprite:setSprite("player/aqua/aqua_inactive")
    self.slow_mode = false
    self.slow_duration = 3
    self.charge_timer = 0
    self.aqua_circle = aqua_circle(false, 0, 0)
    self:addChild(self.aqua_circle)
    self.aqua_circle_size = 2 -- todo: make it change on magic stats

    self.old_graze_size = self.graze_size_factor
    
end

function AquaSoul:doMovement()
    local speed = self.speed

    if self.allow_focus then
        if Input.down("cancel") then
            speed = speed / 2 -- Focus mode.
            self.graze_size_factor = self.graze_size_factor *1.4
            self.aqua_circle:grow(self.aqua_circle_size)
        else
            self.aqua_circle:shrink()
            self.graze_size_factor = self.old_graze_size
        end
    end

    local move_x, move_y = 0, 0

    -- Keyboard input:
    if Input.down("left")  then move_x = move_x - 1 end
    if Input.down("right") then move_x = move_x + 1 end
    if Input.down("up")    then move_y = move_y - 1 end
    if Input.down("down")  then move_y = move_y + 1 end

    self.moving_x = move_x
    self.moving_y = move_y

    if move_x ~= 0 or move_y ~= 0 then
        local afterimage = AfterImage(self.sprite, 0.4, 0.04)
        if not self:move(move_x, move_y, speed * DTMULT) then
            self.moving_x = 0
            self.moving_y = 0
        else if Input.down("cancel") then
            Game.battle:addChild(afterimage)
        end
    end
    end
end
return AquaSoul