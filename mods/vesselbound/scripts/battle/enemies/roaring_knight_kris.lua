local Knight, super = Class(EnemyBattler)

function Knight:init()
    super.init(self)
    self.name = "Knightmare"
    self:setActor("knight_kris")
    self:setAnimation("battle/idle")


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


    local sprite = self.sprite
    if sprite then
        local glow = Sprite("effects/knight_silhouette_glow/idle_1", 0, 0)
        glow.layer = -1
        glow.alpha = 0.95
        sprite.draw_children_below = 0
        sprite:addChild(glow)
        function glow:draw()
            local host = self.parent
            local name = host and host.sprite
            if name == "idle" then name = "idle_" .. tostring(host.frame or 1) end
            if name then
                local path = "effects/knight_silhouette_glow/" .. name
                if self.current_glow ~= path then
                    if Assets.getTexture(path) then
                        self:setSprite(path)
                        self.alpha = 0.95
                    else
                        self.alpha = 0
                    end
                    self.current_glow = path
                end
            end
            local mode, alpha = love.graphics.getBlendMode()
            love.graphics.setBlendMode("add", "alphamultiply")
            Sprite.draw(self)
            love.graphics.setBlendMode(mode, alpha)
        end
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
    return super.hurt(self, self:scaleIncomingDamage(amount), ...)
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
