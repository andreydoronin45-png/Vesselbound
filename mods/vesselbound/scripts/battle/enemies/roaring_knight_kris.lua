local Knight, super = Class(EnemyBattler)

function Knight:init()
    super.init(self)
    self.name = "Knightmare"
    self:setActor("knight_kris")
    self:setAnimation("battle/idle")
    self.dialogue_offset = {-160, 60}

    for _, sprite in ipairs({self.sprite, self.overlay_sprite}) do
        sprite.flip_x = true
    end
    self.float_time = 0
    self.float_base_y = -11

    self.max_health = 7400
    self.health = self.max_health
    self.tired_percentage = -1
    self.attack = 30
    self.defense = 0
    self.money = 100
    self.spare_points = 0
    self.disable_mercy = true
    self.waves = {"knight_explosion_slashes", "knight_fire_swing", "knight_friendling_dive"}
    self.check = "AT 74 DF 25\n* Kris's soulless body, remade\n into a being of pure darkness."
    self.text = {"* The knight that makes\nwith blackened knife..."}

    local aura_shader = love.graphics.newShader([[
        extern vec3 glow_color;
        extern number alpha_mul;
        vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen_coords) {
            vec4 pixel = Texel(tex, uv) * color;
            if (pixel.a <= 0.01) {
                return vec4(0.0);
            }
            return vec4(glow_color, pixel.a * alpha_mul);
        }
    ]])
    aura_shader:send("glow_color", { 1.0, 0.4549, 0.1373 }) -- #FF7423

    local owner = self
    local sp = self.sprite
    if sp then
        Utils.hook(sp, "draw", function(orig, s)
            local prev_shader = love.graphics.getShader()
            local prev_mode, prev_alpha = love.graphics.getBlendMode()

            local t = owner.float_time or 0
            local pulse = 0.88 + 0.12 * math.sin(t * 5.0)
            local spread = 2.8 + math.sin(t * 3.5) * 0.6 

            love.graphics.setBlendMode("add")
            love.graphics.setShader(aura_shader)
            Draw.setColor(1, 1, 1, 1)

            aura_shader:send("alpha_mul", 0.26 * pulse)
            local outer_offsets = {
                { -spread, 0 }, { spread, 0 }, { 0, -spread }, { 0, spread },
                { -spread * 0.72, -spread * 0.72 }, { spread * 0.72, -spread * 0.72 },
                { -spread * 0.72,  spread * 0.72 }, { spread * 0.72,  spread * 0.72 },
            }
            for _, off in ipairs(outer_offsets) do
                love.graphics.push()
                love.graphics.translate(off[1], off[2])
                orig(s)
                love.graphics.pop()
            end

            aura_shader:send("alpha_mul", 0.58 * pulse)
            local inner_offsets = {
                { -1.3, 0 }, { 1.3, 0 }, { 0, -1.3 }, { 0, 1.3 },
                { -0.9, -0.9 }, { 0.9, -0.9 }, { -0.9, 0.9 }, { 0.9, 0.9 },
            }
            for _, off in ipairs(inner_offsets) do
                love.graphics.push()
                love.graphics.translate(off[1], off[2])
                orig(s)
                love.graphics.pop()
            end

            love.graphics.setShader(prev_shader)
            love.graphics.setBlendMode(prev_mode, prev_alpha)
            Draw.setColor(1, 1, 1, 1)

            orig(s)
        end)
    end
end

function Knight:getNextWaves()
    if self.wave_override then return super.getNextWaves(self) end
    local turn = math.max(1, Game.battle.turn_count)
    return {self.waves[(turn - 1) % 3 + 1]}
end

function Knight:getAttackDamage(damage, battler, points)
    if damage and damage > 0 then
        return super.getAttackDamage(self, damage, battler, points)
    end
    local base = MathUtils.round(super.getAttackDamage(self, damage or 0, battler, points or 0))
    return math.ceil(math.max(0, base) * 0.6)
end

function Knight:scaleIncomingDamage(amount)
    if amount > 0 then
        return math.ceil(amount * 0.6)
    end
    return amount
end

function Knight:hurt(amount, ...)
    self.knight_hurt_remaining = self.hurt_timer
    return super.hurt(self, self:scaleIncomingDamage(amount), ...)
end

function Knight:onHurt(damage, battler)
    if damage > 200 then
        super.onHurt(self, damage, battler)
        self:getActiveSprite().flip_x = false
        self.hurt_timer = 0.09 * 3
    else
        if not self.overlay_sprite.visible then
            self.sprite:shake(9, 0, 1, 2 / 30, true)
        else
            self.hurt_timer = math.min(self.hurt_timer, self.knight_hurt_remaining or 0.09 * 3)
        end
    end
end

function Knight:onAct(battler, name)
    if name == "Standard" and battler and battler.chara
        and (battler.chara.id == "susie" or battler.chara.id == "ralsei") then
        return "* There was nothing else to say."
    end
    return super.onAct(self, battler, name)
end

function Knight:update()
    super.update(self)
    self.float_time = self.float_time + DT
    local y = self.float_base_y + math.sin(self.float_time * 2.4) * 3
    self.sprite.y = y
    if self.overlay_sprite then self.overlay_sprite.y = y end
end

function Knight:onDefeat(damage, battler)
    self:onDefeatFatal(damage, battler)
end

function Knight:onDefeatFatal(damage, battler)
    if self.done_state or self.defeated then return end
    self.defeated = true
    super.onDefeatFatal(self, damage, battler)
end

return Knight
