local KnightFireSwing, super = Class(Wave)

local RAMP_TIME = 10
local ARENA_WIDTH, ARENA_HEIGHT = 220, 200
local BEGIN_INTERVAL = 0.88
local END_INTERVAL = 0.72
local POSE_STEP = 0.083
local LAST_FRAME_HOLD = 0.19

function KnightFireSwing:init()
    super.init(self)
    self.time = 11
    self:setArenaSize(ARENA_WIDTH, ARENA_HEIGHT)
end

function KnightFireSwing:onArenaEnter()
    self:setArenaSize(ARENA_WIDTH, ARENA_HEIGHT)
end

function KnightFireSwing:setAttackFrame(attacker, frame)
    if attacker and attacker.parent then
        attacker:setSprite("attack_" .. tostring(frame))
    end
end

function KnightFireSwing:playSwordAnimation(attacker)
    for frame = 5, 9 do
        local f = frame
        self.timer:after((frame - 5) * POSE_STEP, function()
            self:setAttackFrame(attacker, f)
        end)
    end
    self.timer:after(4 * POSE_STEP + LAST_FRAME_HOLD, function()
        if attacker and attacker.parent then
            attacker:setAnimation("battle/idle")
        end
    end)
end

function KnightFireSwing:onStart()
    self:setArenaSize(ARENA_WIDTH, ARENA_HEIGHT)
    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(true) end
    self.base_y = {}
    for _, attacker in ipairs(self:getAttackers()) do
        self.base_y[attacker] = attacker.y
    end
    local soul = Game.battle.soul
    self.soul_base_y = soul and soul.y or 0

    self.timer:script(function(wait)
        local elapsed = 0
        while elapsed < self.time - 1 do
            local t = math.min(elapsed / RAMP_TIME, 1)
            local interval = BEGIN_INTERVAL + (END_INTERVAL - BEGIN_INTERVAL) * t
            wait(interval)
            if not Game.battle or not Game.battle.soul then return end
            for _, attacker in ipairs(self:getAttackers()) do
                self:playSwordAnimation(attacker)

                local x, y = attacker:getRelativePos(
                    attacker.width / 2, attacker.height / 2, Game.battle)
                local dir = Game.battle.soul.x < x and math.pi or 0
                local speed = 7.2 + (11.7 - 7.2) * t
                Assets.playSound("laz_c")
                self:spawnBullet("knight_fire_sword", x, y, dir, speed)
            end
            elapsed = elapsed + interval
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
            Game.battle.timer:tween(0.5, attacker, {y = base_y}, "out-quad")
        end
    end
end

return KnightFireSwing
