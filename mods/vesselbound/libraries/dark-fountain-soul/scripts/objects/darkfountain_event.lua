---@class DarkFountainEvent : Object
---
---@field x number
---@field y number
---
---@field callback fun()
---
---@overload fun(...) : DarkFountainEvent
local DarkFountainEvent, super = Class(Object, "DarkFountainEvent")

---@param x         number      The x-coordinate the soul will spawn at.
---@param y         number      The y-coordinate the soul will spawn at.
---@param callback  function    A function that will be called when the fade has finished. (Should be used to load the Light World room!)
function DarkFountainEvent:init(x, y, callback)
    super.init(self, 0, 0)

    self.layer = WORLD_LAYERS["top"]

    self.sprite = Assets.getTexture("player/heart")
    self.sprite_x = x
    self.sprite_y = y

    Assets.playSound("great_shine")

    self.siner = 0;
    self.t = -10;
    self.con = 0;
    self.rs = 0;
    self.ds2 = 0;
    self.ds3 = 0;
    self.soundcon = 0;

    self.fountain = Game.world:getEvent("darkfountain")

    self.callback = callback or nil
end

function DarkFountainEvent:draw()
    super.draw(self)

    self.siner = self.siner + (1.5 * DTMULT)

    if self.t >= 400 then
        self.rs = self.rs + (0.5 * DTMULT)

        for i = 1, 12 do
            Draw.setColor(COLORS.white, (self.rs / 16) - (i / 12))
            Draw.rectangle("fill", 320 - (i * i) - (self.rs * i), 0, (320 + (i * i) + (self.rs * i)) - (320 - (i * i) - (self.rs * i)), 500)
        end
    end

    local r, g, b, a = Game:getSoulColor()
    Draw.setColor({r, g, b})
    Draw.draw(self.sprite, self.sprite_x, self.sprite_y, 0, 1, 1, self.sprite:getWidth() / 2, self.sprite:getHeight() / 2)
    Draw.setColor({r, g, b}, 1.6 - (self.siner / 16))
    Draw.draw(self.sprite, self.sprite_x, self.sprite_y, 0, self.siner / 4, self.siner / 4, self.sprite:getWidth() / 2, self.sprite:getHeight() / 2)
    Draw.setColor({r, g, b}, 1.6 - (self.siner / 24))
    Draw.draw(self.sprite, self.sprite_x, self.sprite_y, 0, self.siner / 8, self.siner / 8, self.sprite:getWidth() / 2, self.sprite:getHeight() / 2)

    self.t = self.t + DTMULT

    if self.t >= 20 then
        if self.soundcon == 0 then
            self.soundcon = 1
            Assets.playSound("usefountain")
        end
    end

    if self.t >= 70 and self.t <= 240 then
        self.fountain.adjust = 1
        self.fountain.eyebody = self.fountain.eyebody * 0.98

        self.sprite_y = self.sprite_y - DTMULT
    end

    if self.t >= 240 and self.t <= 245 then
        self.fountain.adjust = 2

        self.t = 300
    end

    if self.t >= 390 and self.t <= 395 then
        self.t = 400
        self.siner = 3

        if self.soundcon == 1 then
            self.soundcon = 2
            Assets.playSound("revival")
        end
    end

    if self.t >= 450 then
        self.ds2 = self.ds2 + (0.02 * DTMULT)

        Draw.setColor(COLORS.white, self.ds2)
        Draw.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end

    if self.t >= 520 then
        self.ds3 = self.ds3 + (0.01 * DTMULT)

        Draw.setColor(COLORS.black, self.ds3)
        Draw.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end

    if self.t >= 650 then
        -- Сначала вызываем колбэк, пока наш чёрный оверлей ещё рисуется
        if self.callback ~= nil then
            self.callback()
            self.callback = nil -- защита от повторного вызова
        end
        -- И только потом удаляемся
        self:remove()
    end
end

return DarkFountainEvent