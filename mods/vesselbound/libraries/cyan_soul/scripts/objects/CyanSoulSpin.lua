local CyanSoulSpin, super = Class(Object)

function CyanSoulSpin:init(soul, turns, duration, start_rotation, spin_angle)
    super.init(self, 0, 0)
    self.soul = soul
    self.turns = turns or 4
    self.duration = duration or 0.48
    self.start_rotation = start_rotation or 0
    self.end_rotation = self.start_rotation + (spin_angle or ((math.pi / 2) * self.turns))
    self.counterclockwise = self.end_rotation < self.start_rotation
    self.timer = 0
    self.finish_timer = 0
    self.finishing = false

    self.finish_frame_time = (self.turns >= 4) and 0.075 or 0.045
    self.layer = 6

    self.scale = 1.5
    self.attach_distance = 9
    self.origin_x = 32
    self.origin_y = 47

    self.collider = Hitbox(self, -4, -32, 8, 32)

    self.last_cut_rotation = self.start_rotation
    self.sweep_step = math.rad(5)
    self.grace_samples = 48

    self:setTransformForSoulRotation(self.start_rotation)
end

function CyanSoulSpin:setTransformForSoulRotation(soul_rotation)
    local tip_angle = soul_rotation + (math.pi / 2)
    self:setPosition(
        math.cos(tip_angle) * self.attach_distance,
        math.sin(tip_angle) * self.attach_distance
    )
    self.rotation = soul_rotation + math.pi
end

function CyanSoulSpin:collectCutBullets(cut)
    if not Game.stage or not self.collider then return end

    Object.startCache()
    for _, bullet in ipairs(Game.stage:getObjects(Bullet)) do
        if bullet.parent and bullet.collider and bullet.cyan_knife_destroyable ~= false
            and self.collider:meetsObject(bullet) then
            cut[bullet] = true
        end
    end
    Object.endCache()
end

function CyanSoulSpin:cutSwept(from_rotation, to_rotation)
    local cut = {}
    local delta = to_rotation - from_rotation
    local steps = math.max(1, math.ceil(math.abs(delta) / self.sweep_step))

    for i = 1, steps do
        local rotation = from_rotation + (delta * (i / steps))
        self:setTransformForSoulRotation(rotation)
        self:collectCutBullets(cut)
        for bullet in pairs(cut) do
            if bullet.parent and bullet.knight_clash_required and bullet.cyan_knife_destroyable ~= false then
                local soul = self.soul
                if soul and soul.spinning then
                    local progress = Utils.clamp((rotation - soul.spin_from_rotation) / soul.spin_angle, 0, 1)
                    local time = soul.spin_duration * (1 - math.sqrt(1 - progress))
                    soul.spin_timer = time
                    soul.current_rotation = rotation
                    soul.sprite.rotation = rotation
                    self.timer = time
                    self.last_cut_rotation = rotation
                    self:setTransformForSoulRotation(rotation)
                    CyanSoulBreak.destroyBullet(self, bullet)
                    if soul.knight_clash then return end
                end
            end
        end
    end

    for bullet in pairs(cut) do
        if bullet.parent then
            CyanSoulBreak.destroyBullet(self, bullet)
        end
    end

    self:setTransformForSoulRotation(to_rotation)
    self.last_cut_rotation = to_rotation
end

function CyanSoulSpin:syncToSoul(do_cut, rotation_override)
    local soul_rotation
    if rotation_override ~= nil then
        soul_rotation = rotation_override
    elseif self.finishing then
        soul_rotation = self.end_rotation
    else
        soul_rotation = (self.soul and self.soul.current_rotation or self.start_rotation)
    end

    if do_cut and not self.finishing and self.soul and self.soul.spinning then
        self:cutSwept(self.last_cut_rotation or soul_rotation, soul_rotation)
    else
        self:setTransformForSoulRotation(soul_rotation)
    end
end

function CyanSoulSpin:update()
    if self.parent and self.parent.knight_clash then
        super.update(self)
        return
    end
    if self.finishing then
        self.finish_timer = self.finish_timer + DT

        if self.finish_timer >= self.finish_frame_time then
            self:remove()
            return
        end
    else
        self.timer = self.timer + DT
        if self.timer >= self.duration then
            self.timer = self.duration
            self.finishing = true
            self.finish_timer = 0
            self.last_cut_rotation = self.end_rotation
            self:setTransformForSoulRotation(self.end_rotation)
        else
            self:syncToSoul(true)
        end
    end

    super.update(self)
end

function CyanSoulSpin:draw()
    local frame
    if self.finishing then
        frame = 8
    else
        local revolutions = self.turns / 4
        local progress = (self.timer / self.duration) * revolutions
        local cycle = progress - math.floor(progress)
        frame = math.min(math.floor(cycle * 8) + 1, 8)
    end

    local texture = Assets.getTexture("cyan_soul/spin/" .. tostring(frame))

    love.graphics.setColor(1, 1, 1, 1)
    local scale_x = self.counterclockwise and -self.scale or self.scale
    if texture then
        love.graphics.draw(texture, 0, 0, 0, scale_x, self.scale, self.origin_x, self.origin_y)
    else
        love.graphics.setColor(0, 1, 1, 1)
        love.graphics.rectangle("fill", -4 * self.scale, -32 * self.scale,
            8 * self.scale, 32 * self.scale)
    end

    if DEBUG_RENDER and self.collider then
        self.collider:draw(0, 1, 1, 1)
    end

    super.draw(self)
end

return CyanSoulSpin
