local KnightVolatileStar, super = Class(Bullet)

function KnightVolatileStar:init(x, y, angle, speed, delay, child_count)
    super.init(self, x, y, "bullets/explosion_star")
    self:setOrigin(0.5, 0.5)
    self:setScale(1.15)
    self:setHitbox(7, 7, 15, 15)
    self.physics.direction = angle
    self.physics.speed = speed or 3.2

    self.can_graze = true
    self.cyan_knife_destroyable = false
    self.destroy_on_hit = true
    self.tp = 0.25
    self.cyan_tp_pellets = 1
    self.age = 0
    self.state = "travel"
    self.flash_timer = 0
    self.explode_delay = delay or 0.65
    self.child_count = child_count or 4
    self.spawn_x, self.spawn_y = x, y
end

function KnightVolatileStar:canGraze()
    if self.grazed or self.age < 0.15 then return false end
    local px, py = self.x - self.spawn_x, self.y - self.spawn_y
    return px * px + py * py >= 20 * 20
end

function KnightVolatileStar:onCyanKnifeCut()
    self:remove()
end

function KnightVolatileStar:explode()
    if not self.parent then return end
    Assets.playSound("knight_star_explosion_close", 0.7, 1.25)
    local burst = self.wave:spawnSprite("bullets/explosion_ball", self.x, self.y, BATTLE_LAYERS["below_soul"])
    burst:setOrigin(0.5, 0.5)
    burst:setScale(0.25)
    burst.color = {1, 0.45, 0.15}
    burst.alpha = 0.55
    self.wave.timer:tween(0.22, burst, {scale_x = 0.8, scale_y = 0.8, alpha = 0}, "out-quad", function()
        if burst.parent then burst:remove() end
    end)
    local count = self.child_count
    local phase = love.math.random() * math.pi * 2
    for i = 1, count do
        local angle = phase + (i - 1) * math.pi * 2 / count
        local star = self.wave:spawnBullet("knight_explosion_star", self.x, self.y, angle, 1.05)
        star:setScale(0.72)
        star.physics.speed = 4.2
        star.layer = BATTLE_LAYERS["bullets"] + 2
        self.wave.explosion_stars[#self.wave.explosion_stars + 1] = star
    end
    self:remove()
end

function KnightVolatileStar:update()
    self.age = self.age + DT
    if self.state == "travel" then
        self.physics.speed = math.max(0, self.physics.speed - DT * 6.5)
        self.rotation = self.rotation + DT * math.pi * 2.2
        self.alpha = 1
        self.cyan_knife_destroyable = self.age >= 0.15
        if self.age >= self.explode_delay or self.physics.speed <= 0.25 then
            self.state = "flash"
            self.physics.speed = 0
            self.flash_timer = 0
        end
    elseif self.state == "flash" then
        self.flash_timer = self.flash_timer + DT
        self.rotation = self.rotation + DT * math.pi * 4
        self.alpha = 0.65 + 0.35 * math.sin(math.min(1, self.flash_timer / 0.34) * math.pi)
        if self.flash_timer >= 0.34 then
            self:explode()
            return
        end
    end
    super.update(self)
end

return KnightVolatileStar
