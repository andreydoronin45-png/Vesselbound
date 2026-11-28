---@class Bullet : Object
---@field aqua_slowed boolean
---@field burnt_pan_fraction number
---@field aqua_slow_factor number
local Bullet, super = HookSystem.hookScript(Bullet)

function Bullet:init(...)
    self.aqua_slow_factor = 0.5
    super.init(self, ...)
end

-- Arena-mask bullets use parent-local positions, while the SOUL uses battle
-- coordinates. Compare both in screen space so the barrier reaches the real
-- projectile location (especially Explosion Slashes and their stars).
local function inAuraRange(bullet, soul, aura)
    if not aura or (aura.scale_x or 0) <= 0 or (aura.scale_y or 0) <= 0 then
        return false
    end
    local radius = math.min(aura.width * aura.scale_x,
                                  aura.height * aura.scale_y) / 2
    local bullet_x, bullet_y = bullet:getScreenPos()
    local soul_x, soul_y = soul:getScreenPos()
    return Utils.dist(bullet_x, bullet_y, soul_x, soul_y) <= radius
end

function Bullet:update()
    local soul = Game.battle and Game.battle.soul
    local aura = soul and soul.aqua_circle
    local in_range = aura and inAuraRange(self, soul, aura)

    if soul and soul.cyan_active then
        -- Cyan Patience should slow bullets *while* the aura is active,
        -- rather than multiplying their speed once and setting a permanent flag.
        -- Explosion Stars recalculate physics.speed every update, so the old
        -- one-time reduction was immediately overwritten and became invisible.
        if in_range and soul.isPatienceActive and soul:isPatienceActive() then
            local physics = self.physics
            if physics then
                -- Reduce speed only for this frame's actual physics movement.
                -- Restore it afterwards so scripted speed curves, and bullets
                -- leaving the barrier, retain their intended original values.
                local speed = physics.speed
                local speed_x = physics.speed_x
                local speed_y = physics.speed_y
                local gravity = physics.gravity
                local factor = self.aqua_slow_factor or 0.5
                if speed ~= nil then physics.speed = speed * factor end
                if speed_x ~= nil then physics.speed_x = speed_x * factor end
                if speed_y ~= nil then physics.speed_y = speed_y * factor end
                if gravity ~= nil then physics.gravity = gravity * factor end
                super.update(self)
                physics.speed = speed
                physics.speed_x = speed_x
                physics.speed_y = speed_y
                physics.gravity = gravity
                return
            end
        end
    elseif in_range and not self.aqua_slowed then
        -- Retain the playable_flowers Aqua SOUL's original one-time behavior.
        if self.physics.speed ~= nil then
            self.physics.speed = self.physics.speed * self.aqua_slow_factor
        end
        if self.physics.speed_x ~= nil then
            self.physics.speed_x = self.physics.speed_x * self.aqua_slow_factor
        end
        if self.physics.speed_y ~= nil then
            self.physics.speed_y = self.physics.speed_y * self.aqua_slow_factor
        end
        if self.physics.gravity ~= nil then
            self.physics.gravity = self.physics.gravity * self.aqua_slow_factor
        end
        self.aqua_slowed = true
    end
    super.update(self)
end

return Bullet
