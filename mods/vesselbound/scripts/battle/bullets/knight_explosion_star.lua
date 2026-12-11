local KnightExplosionStar, super = Class(Bullet)

KnightExplosionStar.GLOW_SHADER = love.graphics.newShader([[
    extern vec3 target_color;
    extern number alpha_mul;
    vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen_coords) {
        vec4 pixel = Texel(tex, uv) * color;
        float lum = max(pixel.r, max(pixel.g, pixel.b));
        return vec4(target_color * lum, pixel.a * alpha_mul);
    }
]])
KnightExplosionStar.GLOW_SHADER:send("target_color", { 1.0, 0.4549, 0.1373 }) -- #FF7423

KnightExplosionStar.STAR_SHADER = love.graphics.newShader([[
    extern vec3 orange_col;
    vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen_coords) {
        vec4 pixel = Texel(tex, uv) * color;
        if (pixel.a <= 0.01) return vec4(0.0);

        float max_c = max(pixel.r, max(pixel.g, pixel.b));
        float min_c = min(pixel.r, min(pixel.g, pixel.b));
        float saturation = (max_c > 0.001) ? ((max_c - min_c) / max_c) : 0.0;

        vec3 base_white = vec3(max_c);
        vec3 tinted = orange_col * max_c;
        vec3 final_rgb = mix(base_white, tinted, smoothstep(0.05, 0.45, saturation));

        return vec4(final_rgb, pixel.a);
    }
]])
KnightExplosionStar.STAR_SHADER:send("orange_col", { 1.0, 0.4549, 0.1373 }) -- #FF7423

function KnightExplosionStar:init(x, y, angle, lifetime)
    super.init(self, x, y, "bullets/explosion_star")
    self:setOrigin(0.5, 0.5)
    self:setScale(0.85)
    self:setHitbox(8, 8, 13, 13)
    self.physics.direction = angle
    self.physics.speed = 5.2

    self.can_graze = true
    self.cyan_knife_destroyable = false
    self.destroy_on_hit = true
    self.tp = 0.25
    self.cyan_tp_pellets = 1
    self.age = 0
    self.lifetime = lifetime or 1.5
    self.spawn_x, self.spawn_y = x, y

    self.glow_tex = Assets.getTexture("effects/frostveil_hazy_glow")
        or Assets.getTexture("bullets/frostveil_hazy_glow")
end

function KnightExplosionStar:canGraze()
    if self.grazed or self.age < 0.18 then return false end
    local px, py = self.x - self.spawn_x, self.y - self.spawn_y
    return px * px + py * py >= 34 * 34
end

function KnightExplosionStar:update()
    self.age = self.age + DT
    self.physics.speed = 5.2 * math.max(0, 1 - self.age / 4)
    self.rotation = self.age * math.pi * 4 / 5
    if self.age > self.lifetime - 0.5 then self.alpha = math.max(0, (self.lifetime - self.age) / 0.5) end
    if self.age >= self.lifetime then self:remove() return end
    super.update(self)
    local dx, dy = self.x - self.spawn_x, self.y - self.spawn_y
    self.cyan_knife_destroyable = self.age >= 0.18 and dx * dx + dy * dy >= 20 * 20
end

function KnightExplosionStar:draw()
    local prev_shader = love.graphics.getShader()

    if self.glow_tex and self.alpha > 0 then
        local prev_mode, prev_alpha = love.graphics.getBlendMode()
        love.graphics.setBlendMode("add")
        love.graphics.setShader(KnightExplosionStar.GLOW_SHADER)
        KnightExplosionStar.GLOW_SHADER:send("alpha_mul", self.alpha * 0.16)

        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(
            self.glow_tex,
            self.width / 2,
            self.height / 2,
            -self.rotation * 0.5,
            0.35,
            0.35,
            self.glow_tex:getWidth() / 2,
            self.glow_tex:getHeight() / 2
        )

        love.graphics.setBlendMode(prev_mode, prev_alpha)
        love.graphics.setColor(1, 1, 1, 1)
    end

    love.graphics.setShader(KnightExplosionStar.STAR_SHADER)
    super.draw(self)

    love.graphics.setShader(prev_shader)
end

return KnightExplosionStar
