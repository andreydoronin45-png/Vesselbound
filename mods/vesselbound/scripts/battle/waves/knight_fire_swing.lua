local KnightFireSwing, super = Class(Wave)

local RAMP_TIME = 10
local ARENA_WIDTH, ARENA_HEIGHT = 220, 200
local BEGIN_INTERVAL = 0.88
local END_INTERVAL = 0.72
local POSE_STEP = 0.083
local LAST_FRAME_HOLD = 0.19
local POSE_CENTER_Y = {
    idle = 66.5,
    attack_5 = 65,
    attack_6 = 66,
    attack_7 = 66,
    attack_8 = 69,
    attack_9 = 69
}

function KnightFireSwing:init()
    super.init(self)
    self.time = 11
    self.tier = math.min(3, math.floor((math.max(1, Game.battle.turn_count) - 1) / 3) + 1)

    self:setArenaSize(ARENA_WIDTH, ARENA_HEIGHT)
end

function KnightFireSwing:onArenaEnter()
    self:setArenaSize(ARENA_WIDTH, ARENA_HEIGHT)
end

function KnightFireSwing:setAttackFrame(attacker, frame)
    if attacker and attacker.parent then
        attacker:setSprite("attack_" .. tostring(frame))
        if self.tier >= 2 and self.original[attacker] then
            for _, sprite in ipairs({attacker.sprite, attacker.overlay_sprite}) do
                local original = self.original[attacker][sprite]
                sprite.flip_x = (self.on_left[attacker] and not original.flip_x) or (not self.on_left[attacker] and original.flip_x)
            end
        end
    end
end

function KnightFireSwing:playSwordAnimation(attacker)
    self.animation_serial = (self.animation_serial or 0) + 1
    local serial = self.animation_serial
    for frame = 5, 9 do
        local f = frame
        self.timer:after((frame - 5) * POSE_STEP, function()
            if serial == self.animation_serial and not self.teleporting[attacker] then self:setAttackFrame(attacker, f) end
        end)
    end
    self.timer:after(4 * POSE_STEP + LAST_FRAME_HOLD, function()
        if attacker and attacker.parent and serial == self.animation_serial and not self.teleporting[attacker] then
            attacker:setAnimation("battle/idle")
            if self.tier >= 2 and self.original[attacker] then
                for _, sprite in ipairs({attacker.sprite, attacker.overlay_sprite}) do
                    local original = self.original[attacker][sprite]
                    sprite.flip_x = (self.on_left[attacker] and not original.flip_x) or (not self.on_left[attacker] and original.flip_x)
                end
            end
        end
    end)
end

function KnightFireSwing:fire(attacker, t)
    self:playSwordAnimation(attacker)
    local x, y = attacker:getRelativePos(attacker.width / 2, attacker.height / 2, Game.battle)
    local dir = self.tier >= 2 and (self.on_left[attacker] and 0 or math.pi)
        or (Game.battle.soul.x < x and math.pi or 0)
    Assets.playSound("laz_c")
    self:spawnBullet("knight_fire_sword", x, y, dir, 7.2 + (11.7 - 7.2) * t,
        self.tier >= 2 and 0.24 or 0.28)
end

function KnightFireSwing:teleport(attacker, wait)
    local state = self.original[attacker]
    local left = self.on_left[attacker]
    self.teleporting[attacker] = true
    local sprites = {attacker.sprite, attacker.overlay_sprite}
    for _, sprite in ipairs(sprites) do
        local original = state[sprite]
        local pivot_x = sprite:getScaleOriginExact()
        local offset = sprite:getOffset()
        local center_y = POSE_CENTER_Y[sprite.sprite] or (sprite.texture and sprite.texture:getHeight() / 2 or sprite.height / 2)
        sprite:setScaleOriginExact(pivot_x, offset[2] + center_y)
        self.timer:tween(0.30, sprite, {scale_y = original.scale_y * 0.08}, "in-quad")
    end
    self.timer:tween(0.30, attacker, {x = attacker.x + (left and 18 or -18)}, "in-quad")
    wait(0.30)
    if not attacker.parent then return end
    for _, sprite in ipairs(sprites) do sprite.visible = false end
    wait(0)
    if not attacker.parent then return end
    local cx = Game.battle.arena:getCenter()
    self.on_left[attacker] = not left
    attacker.x = left and state.x or (2 * cx - state.x + 25)
    for _, sprite in ipairs(sprites) do
        local original = state[sprite]
        sprite.scale_y = original.scale_y
        sprite.scale_origin_x = original.scale_origin_x
        sprite.scale_origin_y = original.scale_origin_y
        sprite.scale_origin_exact = original.scale_origin_exact
        sprite.flip_x = (left and original.flip_x) or (not left and not original.flip_x)
        sprite.visible = original.visible
    end
    self.teleporting[attacker] = nil
end

function KnightFireSwing:onStart()
    self:setArenaSize(ARENA_WIDTH, ARENA_HEIGHT)
    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(true) end
    self.base_y = {}
    self.original = {}
    self.on_left = {}
    self.teleporting = {}
    for _, attacker in ipairs(self:getAttackers()) do
        self.base_y[attacker] = attacker.y
        local state = {x = attacker.x}
        for _, sprite in ipairs({attacker.sprite, attacker.overlay_sprite}) do
            state[sprite] = {
                scale_y = sprite.scale_y,
                flip_x = sprite.flip_x,
                visible = sprite.visible,
                scale_origin_x = sprite.scale_origin_x,
                scale_origin_y = sprite.scale_origin_y,
                scale_origin_exact = sprite.scale_origin_exact
            }
        end
        self.original[attacker] = state
        self.on_left[attacker] = false
    end
    local soul = Game.battle.soul
    self.soul_base_y = soul and soul.y or 0

    self.timer:script(function(wait)
        local elapsed = 0
        local swing = 0
        while elapsed < self.time - 1 do
            local t = math.min(elapsed / RAMP_TIME, 1)
            local interval = BEGIN_INTERVAL + (END_INTERVAL - BEGIN_INTERVAL) * t
            swing = swing + 1
            local teleport = self.tier >= 2 and swing % 3 == 0 and elapsed + interval < self.time - 0.5
            wait(teleport and interval - 0.30 or interval)
            elapsed = elapsed + interval
            if not Game.battle or not Game.battle.soul then return end
            for _, attacker in ipairs(self:getAttackers()) do
                if teleport then
                    self:teleport(attacker, wait)
                    elapsed = elapsed + DT
                end
                if not attacker.parent then return end
                self:fire(attacker, t)
                if self.tier == 3 and swing % 3 == 1 and elapsed < self.time - 1.6 then
                    wait(0.12)
                    self:teleport(attacker, wait)
                    elapsed = elapsed + 0.42 + DT
                    if not attacker.parent then return end
                    self:fire(attacker, t)
                end
            end
        end
    end)
end

function KnightFireSwing:update()
    super.update(self)
    if not Game.battle or not Game.battle.soul or not self.base_y then return end
    local delta_y = Game.battle.soul.y - self.soul_base_y
    for attacker, base_y in pairs(self.base_y) do
        if attacker.parent then
            local target_y = base_y + delta_y
            attacker.y = attacker.y + (target_y - attacker.y) * math.min(DT * 3, 1)
        end
    end
end

function KnightFireSwing:onEnd(death)
    super.onEnd(self, death)
    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(false) end
    if not self.base_y then return end
    for attacker, base_y in pairs(self.base_y) do
        if attacker.parent then
            attacker:setAnimation("battle/idle")
            local state = self.original[attacker]
            if state then
                attacker.x = state.x
                for _, sprite in ipairs({attacker.sprite, attacker.overlay_sprite}) do
                    local original = state[sprite]
                    sprite.scale_y = original.scale_y
                    sprite.scale_origin_x = original.scale_origin_x
                    sprite.scale_origin_y = original.scale_origin_y
                    sprite.scale_origin_exact = original.scale_origin_exact
                    sprite.flip_x = original.flip_x
                    sprite.visible = original.visible
                end
            end
            Game.battle.timer:tween(0.5, attacker, {y = base_y}, "out-quad")
        end
    end
end

return KnightFireSwing
