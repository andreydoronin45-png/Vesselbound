local HandBullet, super = Class(Bullet)

function HandBullet:init(x, y, hand_type, speed_mult)
    local sprite_map = {
        [1] = "bullets/spr_handbullet_old_u",
        [2] = "bullets/spr_handbullet_old_d",
        [3] = "bullets/spr_handbullet_old_r",
        [4] = "bullets/spr_handbullet_old_l",
        [5] = "bullets/spr_handbullet_old_u",
    }

    local spr = sprite_map[hand_type or 2] or "bullets/spr_handbullet_old_d"
    super.init(self, x, y, spr)

    self:setOrigin(0, 0)
    self:setScale(2, 2)
    self.alpha = 0
    self.remove_offscreen = false
    self.destroy_on_hit = false
    self.can_graze = false

    self.hand_type = hand_type or 2
    self.speed_mult = speed_mult or 1.0
    self.moved = false
    self.fires = {}

    self.dist_accum = 999
    self.fire_spacing = 32

    local arena = Game.battle and Game.battle.arena
    local aw = arena and arena.width or 210
    local ah = arena and arena.height or 175

    local m = self.speed_mult
    local horiz_speed = (aw / 22) * m
    local arc_depth = ah * 0.08
    local flight_frames = (aw + 50) / (aw / 22)
    local init_vy = (4 * arc_depth / flight_frames) * m
    local grav = (2 * init_vy / flight_frames) * m

    local vert_speed = (ah / 24) * m

    if self.hand_type == 1 then
        self.physics.speed_x = horiz_speed
        self.physics.speed_y = init_vy
        self.physics.gravity = grav
        self.physics.gravity_direction = math.rad(-90)
    elseif self.hand_type == 2 then
        self.physics.speed_x = -horiz_speed
        self.physics.speed_y = -init_vy
        self.physics.gravity = grav
        self.physics.gravity_direction = math.rad(90)
    elseif self.hand_type == 3 then
        self.physics.speed_y = vert_speed
    elseif self.hand_type == 4 then
        self.physics.speed_y = -vert_speed
    elseif self.hand_type == 5 then
        self.physics.speed_x = horiz_speed
    end
end

function HandBullet:onDamage(soul)
    if self.alpha >= 1 and not self.moved then
        super.onDamage(self, soul)
    end
end

function HandBullet:triggerFire()
    if self.moved then return end
    self.moved = true

    local soul = Game.battle and Game.battle.soul
    local arena = Game.battle and Game.battle.arena
    local target_x = soul and soul.x or (arena and arena.x or 320)
    local target_y = soul and soul.y or (arena and arena.y or 240)

    Assets.playSound("noise", 0.5, 0.65)

    for _, fire in ipairs(self.fires) do
        if not fire:isRemoved() then
            fire.launched = true
            fire.physics.speed = 5.5 * self.speed_mult
            fire.physics.direction = MathUtils.angle(fire.x, fire.y, target_x, target_y)
            fire.remove_offscreen = true
        end
    end
end

function HandBullet:update()
    local prev_x, prev_y = self.x, self.y
    super.update(self)

    for i = #self.fires, 1, -1 do
        local fire = self.fires[i]
        if fire:isRemoved() then
            table.remove(self.fires, i)
        elseif fire.launched then
            fire.physics.speed = fire.physics.speed + (0.45 * self.speed_mult) * DTMULT
        end
    end

    if not self.moved and self.alpha < 1 then
        self.alpha = math.min(1, self.alpha + (0.25 * self.speed_mult) * DTMULT)
    end

    local arena = Game.battle and Game.battle.arena
    if arena then
        local left = arena:getLeft()
        local right = arena:getRight()
        local top = arena:getTop()
        local bottom = arena:getBottom()

        local fx = self.x + 30
        local fy = self.y + 30

        local is_horiz = (self.hand_type == 1 or self.hand_type == 2 or self.hand_type == 5)
        local within_side = is_horiz
            and (fx >= left and fx <= right)
            or  (not is_horiz and fy >= top and fy <= bottom)

        if not self.moved and within_side then
            local step_dist = MathUtils.dist(prev_x, prev_y, self.x, self.y)
            self.dist_accum = self.dist_accum + step_dist

            if self.dist_accum >= self.fire_spacing then
                self.dist_accum = 0
                if self.wave then
                    local fire = self.wave:spawnBullet("firebullet", fx, fy, 0, 0)
                    fire:setScale(2, 2)
                    fire.remove_offscreen = false
                    fire.launched = false
                    table.insert(self.fires, fire)
                    Assets.playSound("noise", 0.3, 0.85 + (#self.fires * 0.06))
                end
            end
        end

        local out_of_bounds =
            (self.physics.speed_x > 0 and fx > right + 10) or
            (self.physics.speed_x < 0 and fx < left - 10) or
            (self.physics.speed_y < 0 and fy < top - 10) or
            (self.physics.speed_y > 0 and fy > bottom + 10)

        if out_of_bounds then
            self:triggerFire()
        end
    end

    if self.moved then
        self.alpha = self.alpha - (0.2 * self.speed_mult) * DTMULT
        if self.alpha < -0.4 then
            self:remove()
        end
    end
end

return HandBullet
