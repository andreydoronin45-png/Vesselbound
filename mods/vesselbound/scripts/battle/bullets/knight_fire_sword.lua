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

    self.life_time = 0
    self.shine_tex = Assets.getTexture("effects/explosion_vfx_shine")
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

    self.life_time = self.life_time + DT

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

function KnightFireSword:draw()
    super.draw(self)

    if self.shine_tex then
        local mode, alpha_mode = love.graphics.getBlendMode()
        love.graphics.setBlendMode("add")

        local sw = self.shine_tex:getWidth()
        local sh = self.shine_tex:getHeight()

        local pulse = 0.94 + 0.06 * math.sin(self.life_time * 16)
        local alpha = (self.alpha or 1) * 0.32

        local vertical_rot = -self.rotation + math.pi * 0.5
        local cx = (self.width or 16) * 0.5
        local cy = (self.height or 32) * 0.5

        Draw.setColor(1.0, 1.0, 1.0, alpha)
        love.graphics.draw(
            self.shine_tex,
            cx,
            cy,
            vertical_rot,
            0.28 * pulse,
            0.90 * pulse,
            sw * 0.5,
            sh * 0.5
        )

        Draw.setColor(1, 1, 1, 1)
        love.graphics.setBlendMode(mode, alpha_mode)
    end
end

return KnightFireSword
