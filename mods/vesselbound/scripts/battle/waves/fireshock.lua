local FireShockWave, super = Class(Wave)

function FireShockWave:init()
    super.init(self)
    self.time = 13
    self.spawned_effects = {}

    self:setArenaSize(180, 180)
end

function FireShockWave:trackEffect(obj)
    if obj then
        table.insert(self.spawned_effects, obj)
    end
    return obj
end

function FireShockWave:onStart()
    local enemy = self:getAttackers()[1]

    local function applyGrayscale(obj)
        if obj and Assets.getShader("grayscale") then
            obj:addFX(ShaderFX(Assets.getShader("grayscale")), "fireshock_gray")
        end
        return obj
    end

    self.timer:script(function(wait)
        wait(0.25)

        local current_delay = 0.85
        local decay_factor = 0.85

        while not self.finished do
            local x = Game.battle.soul and Game.battle.soul.x or Game.battle.arena.x
            local y = Game.battle.soul and Game.battle.soul.y or Game.battle.arena.y

            if enemy then
                enemy:setAnimation("spellcast")
            end
            Assets.playSound("spellcast", 0.7, 0.95)

            wait(0.18)
            if self.finished then return end

            if enemy then
                enemy:setAnimation("idle")
            end

            local function createParticle(px, py, order, sprite)
                local sprite_obj = Sprite(sprite or "effects/firespell/flame", px, py)
                sprite_obj:setOrigin(0.5, 0.5)
                sprite_obj:setScale(2)
                sprite_obj.layer = BATTLE_LAYERS["above_arena"] - (order or 0)
                applyGrayscale(sprite_obj)
                Game.battle:addChild(sprite_obj)
                return self:trackEffect(sprite_obj)
            end

            local particles = {}

            wait(1/30)
            if self.finished then return end

            if Kristal.getLibConfig("fireshockch5", "ogsound") then
                Assets.playSound("firespell_original")
            else
                Assets.playSound("firespell")
            end

            particles[1] = createParticle(x - 25, y - 20, 1)
            wait(2/30)
            if self.finished then return end
            particles[2] = createParticle(x + 25, y - 20, 2)
            wait(2/30)
            if self.finished then return end
            particles[3] = createParticle(x, y + 20, 3)
            wait(2/30)
            if self.finished then return end

            local burst = IceSpellBurst(x, y)
            burst.layer = BATTLE_LAYERS["above_arena"]
            applyGrayscale(burst)
            Game.battle:addChild(burst)
            self:trackEffect(burst)

            local radius = 16
            local hit_bullet = self:spawnBullet("smallbullet", x, y, 0, 0)
            hit_bullet.visible = false
            hit_bullet.collider = CircleCollider(hit_bullet, 0, 0, radius)

            self.timer:after(5/30, function()
                if hit_bullet and not hit_bullet:isRemoved() then
                    hit_bullet:remove()
                end
            end)

            local soul_x = Game.battle.soul and Game.battle.soul.x or Game.battle.arena.x
            local soul_y = Game.battle.soul and Game.battle.soul.y or Game.battle.arena.y
            local angle = MathUtils.angle(x, y, soul_x, soul_y)

            local flame_bullet = self:spawnBullet("smallbullet", x, y, angle, 5.5)
            flame_bullet:setSprite("effects/firespell/flame")
            flame_bullet:setScale(1.6)
            flame_bullet.rotation = angle - (math.pi / 2)
            flame_bullet.collider = CircleCollider(flame_bullet, flame_bullet.width / 2, flame_bullet.height / 2, 8)
            applyGrayscale(flame_bullet)

            self.timer:every(2/30, function()
                if not flame_bullet or flame_bullet:isRemoved() then
                    return false
                end
                local afterimage = AfterImage(flame_bullet, 0.45)
                afterimage.layer = flame_bullet.layer - 1
                applyGrayscale(afterimage)
                Game.battle:addChild(afterimage)
                self:trackEffect(afterimage)
            end)




            for _, particle in ipairs(particles) do
                for i = 0, 5 do
                    local effect = FireSpellEffect(particle.x, particle.y, false, true)
                    effect:setScale(2)
                    effect.physics.direction = math.rad(60 * i)
                    effect.physics.speed = 8
                    effect.physics.friction = 0.2
                    effect.layer = BATTLE_LAYERS["above_arena"] - 1
                    applyGrayscale(effect)
                    Game.battle:addChild(effect)
                    self:trackEffect(effect)
                end
            end

            wait(1/30)
            for _, particle in ipairs(particles) do
                if particle and not particle:isRemoved() then
                    particle:remove()
                end
            end

            wait(current_delay)
            current_delay = current_delay * decay_factor
        end
    end)
end

function FireShockWave:onEnd()
    self.timer:clear()

    for _, effect in ipairs(self.spawned_effects) do
        if effect and not effect:isRemoved() then
            effect:remove()
        end
    end
    self.spawned_effects = {}

    local enemy = self:getAttackers()[1]
    if enemy then
        enemy:setAnimation("idle")
    end
end

return FireShockWave
