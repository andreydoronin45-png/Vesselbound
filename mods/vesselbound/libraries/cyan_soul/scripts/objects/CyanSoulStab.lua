local CyanSoulStab, super = Class(Object)

function CyanSoulStab:init(angle, duration)
    super.init(self, 0, 0)
    self.angle = angle or (math.pi / 2)
    self.timer = 0
    self.frame_time = (duration or 0.175) / 5
    self.frame_count = 5
    self.duration = self.frame_time * self.frame_count
    self.layer = 5

    self.scale = 1.5
    self.attach_distance = 9
    self.origin_x = 16
    self.origin_y = 31

    self.collider = Hitbox(self, -3, -28, 6, 28)

    self:setPosition(
        math.cos(self.angle) * self.attach_distance,
        math.sin(self.angle) * self.attach_distance
    )
    self.rotation = self.angle + (math.pi / 2)
end

function CyanSoulStab:cutBullets()
    if not Game.stage or not self.collider then return end

    local cut = {}
    Object.startCache()
    for _, bullet in ipairs(Game.stage:getObjects(Bullet)) do
        if bullet.parent and bullet.collider and bullet.cyan_knife_destroyable ~= false
        and self.collider:meetsObject(bullet) then
            table.insert(cut, bullet)
        end
    end
    Object.endCache()

    for _, bullet in ipairs(cut) do
        CyanSoulBreak.destroyBullet(self, bullet)
    end
end

function CyanSoulStab:update()
    if self.parent and self.parent.knight_clash then return end
    self.timer = self.timer + DT

    self:cutBullets()

    if self.timer >= self.duration then
        self:remove()
        return
    end
    super.update(self)
end

function CyanSoulStab:draw()
    local frame = math.min(math.floor(self.timer / self.frame_time) + 1, self.frame_count)
    local texture = Assets.getTexture("cyan_soul/stab/" .. tostring(frame))

    love.graphics.setColor(1, 1, 1, 1)
    if texture then
        love.graphics.draw(texture, 0, 0, 0, self.scale, self.scale, self.origin_x, self.origin_y)
    else
        love.graphics.setColor(0, 1, 1, 1)
        love.graphics.rectangle("fill", -3 * self.scale, -28 * self.scale,
            6 * self.scale, 28 * self.scale)
    end

    if DEBUG_RENDER and self.collider then
        self.collider:draw(0, 1, 1, 1)
    end

    super.draw(self)
end

return CyanSoulStab
