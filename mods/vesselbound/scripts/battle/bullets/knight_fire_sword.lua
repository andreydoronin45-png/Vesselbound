local KnightFireSword, super = Class(Bullet)

local FIRE_INTERVAL = 0.28
local FIRE_SPEED = 3.7
local MAX_BURSTS = 12

function KnightFireSword:init(x, y, dir, speed, fire_interval)
    super.init(self, x, y, "bullets/swing_bullet")
    self:setScale(2)
    self.physics.direction = dir
    self.physics.speed = speed
    self.rotation = dir
    self.physics.match_rotation = true
    self:setHitbox(0, 0, 16, 32)
    self.can_graze = true
    self.cyan_knife_destroyable = false
    self.trail_timer = 0
    self.fire_timer = 0
    self.fire_interval = fire_interval or FIRE_INTERVAL
    self.bursts = 0
end

function KnightFireSword:emitFire()
    if not self.wave or not Game.battle or not Game.battle.arena then return end
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local sx, sy = self:getRelativePos(8, 16, Game.battle)
    if math.abs(sx - cx) > arena.width / 2 + 12
        or math.abs(sy - cy) > arena.height / 2 + 12 then return end

    local dir = self.physics.direction
    local tip_a_x, tip_a_y = self:getRelativePos(8, 2, Game.battle)
    local tip_b_x, tip_b_y = self:getRelativePos(8, 30, Game.battle)
    self.wave:spawnBullet("knight_fire_spark", tip_a_x, tip_a_y,
        dir - math.pi / 4, FIRE_SPEED)
    self.wave:spawnBullet("knight_fire_spark", tip_b_x, tip_b_y,
        dir + math.pi / 4, FIRE_SPEED)
    self.bursts = self.bursts + 1
end

function KnightFireSword:update()
    super.update(self)
    if not self.parent then return end

    self.trail_timer = self.trail_timer + 1
    if self.trail_timer >= 2 then
        self.trail_timer = 0
        local ghost = AfterImage(self.sprite, 0.5, 0.1)
        Game.battle:addChild(ghost)
        ghost.layer = self.layer - 1
    end

    if self.bursts >= MAX_BURSTS then return end
    local tick = DT
    local soul = Game.battle and Game.battle.soul
    local aura = soul and soul.aqua_circle
    if soul and soul.cyan_active and soul.isPatienceActive
        and soul:isPatienceActive() and aura and aura.scale_x > 0 then
        local bx, by = self:getScreenPos()
        local sx, sy = soul:getScreenPos()
        local radius = math.min(aura.width * aura.scale_x,
            aura.height * aura.scale_y) / 2
        if Utils.dist(bx, by, sx, sy) <= radius then
            tick = tick * 0.35
        end
    end
    self.fire_timer = self.fire_timer + tick
    if self.fire_timer >= self.fire_interval then
        self.fire_timer = self.fire_timer - self.fire_interval
        self:emitFire()
    end
end

return KnightFireSword
