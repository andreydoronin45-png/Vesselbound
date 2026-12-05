-- A grasping hand: hovers and twitches (telegraph), then lunges at the SOUL.
-- If it connects it GRABS: the SOUL is stunned, the hand squeezes, and a yellow
-- meter appears. Mash CONFIRM (Z) to fill it and break free; if it drains, the SOUL is crushed (game over).
local Hand, super = Class(Bullet)

function Hand:init(x, y, wait, speed)
    super.init(self, x, y, "bullets/tainted/hand")
    self:setScale(2, 2)
    self.wait = wait or 0.5
    self.lunge = speed or 9
    self.t = 0
    self.alpha = 0
    self.collidable = false
    self.destroy_on_hit = false
end

function Hand:onCollide(soul)
    local wave = self.wave
    if self.grabbing or (wave and wave.grab) or Game:hasInvulnerability() then return end
    self.grabbing = true
    self.physics.speed = 0
    self.collidable = false
    soul.can_move = false
    self.soul = soul
    self.grab_t = 0
    self.meter = GraspMeter(Game.battle.arena.x, Game.battle.arena.top - 36)
    Game.battle:addChild(self.meter)
    if wave then wave.grab = self end
    pcall(Assets.playSound, "grab")
    pcall(Assets.playSound, "hurt")
end

function Hand:release(crushed)
    local soul = self.soul
    if soul then soul.can_move = true end
    if self.meter then self.meter:remove(); self.meter = nil end
    if self.wave and self.wave.grab == self then self.wave.grab = nil end
    if crushed and soul then
        -- too slow: the hand crushes the SOUL. Everyone goes down.
        pcall(Assets.playSound, "break2")
        Game.battle:shakeCamera(8)
        Game.battle:hurt(99999, true, "ALL")
    else
        pcall(Assets.playSound, "bump")
    end
    -- fling the hand away
    self.grabbing = false
    self.collidable = false
    self.physics.direction = love.math.random() * math.pi * 2
    self.physics.speed = 12
    self.graphics.fade = 0.08
    self.graphics.fade_to = 0
    self.done_grab = true
    self:setSprite("bullets/tainted/hand_grab_1")
end

function Hand:update()
    super.update(self)
    self.t = self.t + DT
    if self.grabbing then
        local soul = self.soul
        self.grab_t = self.grab_t + DT
        -- squeezing animation: the hand clamps around the soul, pulsing and shaking
        -- fingers close around the soul, then keep squeezing (frames 3/4)
        local f = self.grab_t < 0.06 and 1 or self.grab_t < 0.12 and 2 or self.grab_t < 0.18 and 3 or (math.floor(self.grab_t / 0.09) % 2 == 0 and 3 or 4)
        if f ~= self.frame_shown then self.frame_shown = f; self:setSprite("bullets/tainted/hand_grab_" .. f) end
        local squeeze = 1 + math.sin(self.grab_t * 18) * 0.06
        self:setScale(2 * squeeze, 2 / squeeze)
        self.x = soul.x + math.sin(self.grab_t * 50) * 1.5
        self.y = soul.y - 4
        soul.x = soul.x + math.sin(self.grab_t * 60) * 0.4
        -- meter drains, Z fills it
        local m = self.meter
        m.value = m.value - DT * 0.45
        if Input.pressed("confirm") then m.value = m.value + 0.09 end
        if m.value >= 1 then self:release(false)
        elseif m.value <= 0 then self:release(true) end
        return
    end
    if self.done_grab then return end
    if self.t < self.wait then
        self.alpha = math.min(1, self.t / 0.25)
        self.x = self.x + math.sin(self.t * 40) * 0.6   -- twitching
        -- fingers flex open/closed while it waits
        local f = (math.floor(self.t / 0.12) % 2 == 0) and 1 or 2
        if f ~= self.frame_shown then self.frame_shown = f; self:setSprite("bullets/tainted/hand_grab_" .. f) end
    elseif not self.launched then
        self.launched = true
        self.collidable = true
        local soul = Game.battle.soul
        self.physics.direction = MathUtils.angle(self.x, self.y, soul.x, soul.y)
        self.physics.speed = self.lunge
        self.rotation = self.physics.direction
        self.frame_shown = 1; self:setSprite("bullets/tainted/hand_grab_1")   -- open wide for the lunge
    end
end

function Hand:onRemove(parent)
    if self.grabbing then
        if self.soul then self.soul.can_move = true end
        if self.meter then self.meter:remove() end
    end
    if super.onRemove then super.onRemove(self, parent) end
end

return Hand
