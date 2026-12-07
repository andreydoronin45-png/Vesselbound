local KnightFireSpark, super = Class(Bullet)

function KnightFireSpark:init(x, y, dir, speed)
    super.init(self, x, y, "bullets/knight_fire_rain")
    self:setSprite("bullets/knight_fire_rain", 4 / 30, true)
    self:setScale(0.4)
    self:setOrigin(0.5, 0.5)
    self:setHitbox(5, 5, 6, 8)
    self.physics.direction = dir
    self.physics.speed = speed or 3.7

    if dir then
        self.rotation = dir - math.pi / 2
    end

    self.prev_x = x
    self.prev_y = y

    self.tp = 0.6
    self.can_graze = true
    self.destroy_on_hit = true
    self.cyan_knife_destroyable = true
    self.cyan_tp_pellets = 1
    self.age = 0
    self.alpha = 0
    self.pulse_phase = MathUtils.random(0, math.pi * 2)

    self.hazy_tex = Assets.getTexture("effects/explosion_hazy_glow")

    if self.sprite then
        self.sprite.alpha = 0
    end

    local owner = self
    local flame = self.sprite
    if flame then
        local glow = Sprite("effects/knight_flame_glow/knight_fire_rain_1", -5, -5)
        glow.layer = -1
        glow.alpha = 0
        flame.draw_children_below = 0
        flame:addChild(glow)
        self.glow = glow

        function glow:draw()
            local current = flame.frame or 1
            local path = "effects/knight_flame_glow/knight_fire_rain_" .. tostring(current)
            if self.current_glow ~= path then
                self:setSprite(path)
                self.current_glow = path
            end
            local mode, alpha_mode = love.graphics.getBlendMode()
            love.graphics.setBlendMode("add")
            local a = (owner.alpha or 0) * 0.85
            Draw.setColor(a, a, a, a)
            if self.texture then
                Draw.draw(self.texture, 0, 0)
            end
            Draw.setColor(1, 1, 1, 1)
            love.graphics.setBlendMode(mode, alpha_mode)
        end
    end
end

function KnightFireSpark:update()
    self.age = self.age + DT
    super.update(self)

    local dx = self.x - (self.prev_x or self.x)
    local dy = self.y - (self.prev_y or self.y)
    if (dx * dx + dy * dy) > 0.0001 then
        local move_angle = math.atan2(dy, dx)
        self.rotation = move_angle - math.pi / 2
    end
    self.prev_x = self.x
    self.prev_y = self.y

    local fade_in_time = 0.35
    local fade_out_start = 2.00
    local max_age = 2.40

    local life_alpha = 1
    if self.age < fade_in_time then
        local t = MathUtils.clamp(self.age / fade_in_time, 0, 1)
        life_alpha = t * t * (3 - 2 * t)
        local cur_scale = 0.4 + 1.6 * life_alpha
        self:setScale(cur_scale)
    elseif self.age > fade_out_start then
        local t = MathUtils.clamp((self.age - fade_out_start) / (max_age - fade_out_start), 0, 1)
        life_alpha = 1 - t
        local cur_scale = 2.0 - 0.6 * t
        self:setScale(cur_scale)
    else
        self:setScale(2.0)
    end

    self.alpha = life_alpha
    if self.sprite then
        self.sprite.alpha = life_alpha
    end
    if self.glow then
        self.glow.alpha = 0.85 * life_alpha
    end

    if self.age > max_age then
        self:remove()
    end
end

function KnightFireSpark:draw()
    if self.hazy_tex and (self.alpha or 0) > 0.01 then
        local mode, alpha_mode = love.graphics.getBlendMode()
        love.graphics.setBlendMode("add")

        local hw, hh = self.hazy_tex:getWidth(), self.hazy_tex:getHeight()
        local pulse = 0.90 + 0.10 * math.sin(self.age * 10 + self.pulse_phase)
        local hazy_scale = 0.32 * pulse
        local ha = (self.alpha or 0) * 0.55

        Draw.setColor(1.0, 0.42, 0.08, ha)
        love.graphics.draw(self.hazy_tex, self.width * 0.5, self.height * 0.5, 0, hazy_scale, hazy_scale, hw * 0.5, hh * 0.5)

        Draw.setColor(1, 1, 1, 1)
        love.graphics.setBlendMode(mode, alpha_mode)
    end

    super.draw(self)
end

return KnightFireSpark
