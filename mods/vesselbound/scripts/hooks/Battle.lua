local Battle, super = HookSystem.hookScript(Battle)

local function hasWorldFountainLight()
    if Game.world and Game.world.map and Game.world.map:getEvent("depthfountain") then
        return true
    end
    if Game.world and Game.world.player and Game.world.player:getFX("depthfountain_light") then
        return true
    end
    if Game.world and Game.world.children then
        for _, child in ipairs(Game.world.children) do
            if child.getFX and child:getFX("depthfountain_light") then
                return true
            end
        end
    end
    return false
end

local function getWorldFountainColor()
    if Game.world and Game.world.map then
        local ftn = Game.world.map:getEvent("depthfountain")
        if ftn and ftn.getPaletteColor then
            return ftn:getPaletteColor(ftn.shift)
        end
    end
    return { 0x00 / 255, 0xC5 / 255, 0xFF / 255 }
end

function Battle:init()
    super.init(self)
    self.awesomenessdone = false
end

function Battle:postInit(state, encounter)
    super.postInit(self, state, encounter)

    if not DepthFountainLightFX then return end

    local in_fountain_room = hasWorldFountainLight()
    local enc_force_fx = encounter and encounter.fountain_light_fx

    if not in_fountain_room and not enc_force_fx then
        return
    end

    self._has_fountain_fx = true
    local light_color = (encounter and encounter.fountain_light_color) or getWorldFountainColor()

    for _, battler in ipairs(self.party or {}) do
        if not battler:getFX("depthfountain_light") then
            local fx = DepthFountainLightFX(50, light_color, in_fountain_room and 1.0 or 0.0)
            battler:addFX(fx, "depthfountain_light")
            if not in_fountain_room and fx.fadeTo then
                fx:fadeTo(1.0, 0.35)
            end
        end
    end

    local global_enemy_fx = encounter and encounter.enemy_fx == true
    for _, enemy in ipairs(self.enemies or {}) do
        if global_enemy_fx or enemy.enemy_fx == true then
            local target = enemy.sprite or enemy
            if not target:getFX("depthfountain_light") then
                local fx = DepthFountainLightFX(50, light_color, in_fountain_room and 1.0 or 0.0)
                target:addFX(fx, "depthfountain_light")
                if not in_fountain_room and fx.fadeTo then
                    fx:fadeTo(1.0, 0.35)
                end
            end
        end
    end
end

function Battle:createPartyBattlers()
    if Game.vesselbound_pending_party then
        Game.party = Game.vesselbound_pending_party
    end
    return super.createPartyBattlers(self)
end

function Battle:updateTransition()
    while self.afterimage_count < math.floor(self.transition_timer) do
        for index, battler in ipairs(self.party) do
            local target_x, target_y = unpack(self.battler_targets[index])

            local battler_x = battler.x
            local battler_y = battler.y

            battler.x = Utils.lerp(self.party_beginning_positions[index][1], target_x, (self.afterimage_count + 1) / 10)
            battler.y = Utils.lerp(self.party_beginning_positions[index][2], target_y, (self.afterimage_count + 1) / 10)

            local afterimage = AfterImage(battler, 0.5)
            self:addChild(afterimage)

            battler.x = battler_x
            battler.y = battler_y
        end
        self.afterimage_count = self.afterimage_count + 1
    end

    self.transition_timer = self.transition_timer + 1 * DTMULT

    if self.transition_timer >= 10 then
        self.transition_timer = 10
        if not self.encounter.awesomeness then
            self:setState("INTRO")
        elseif not self.awesomenessdone then
            self.awesomenessdone = true
            self.timer:script(function(wait)
                wait(.5)
                Assets.playSound("tensionhorn")
                wait(8 / 30)
                local src = Assets.playSound("tensionhorn")
                src:setPitch(1.1)
                wait(12 / 30)
                wait(1)
                self:setState("INTRO")
            end)
        end
    end

    for index, battler in ipairs(self.party) do
        local target_x, target_y = unpack(self.battler_targets[index])

        battler.x = Utils.lerp(self.party_beginning_positions[index][1], target_x, self.transition_timer / 10)
        battler.y = Utils.lerp(self.party_beginning_positions[index][2], target_y, self.transition_timer / 10)
    end
    for _, enemy in ipairs(self.enemies) do
        enemy.x = Utils.lerp(self.enemy_beginning_positions[enemy][1], enemy.target_x, self.transition_timer / 10)
        enemy.y = Utils.lerp(self.enemy_beginning_positions[enemy][2], enemy.target_y, self.transition_timer / 10)
    end
end

function Battle:onStateChange(old, new)
    super.onStateChange(self, old, new)

    if new == "TRANSITIONOUT" and self._has_fountain_fx and not hasWorldFountainLight() then
        for _, battler in ipairs(self.party or {}) do
            local fx = battler:getFX("depthfountain_light")
            if fx and fx.fadeTo then
                fx:fadeTo(0.0, 0.30)
            end
        end
        for _, enemy in ipairs(self.enemies or {}) do
            local target = enemy.sprite or enemy
            local fx = target:getFX("depthfountain_light")
            if fx and fx.fadeTo then
                fx:fadeTo(0.0, 0.30)
            end
        end
    end
end

function Battle:returnToWorld()
    if self.vesselbound_solo_ralsei and self.encounter
        and not self.encounter.cleanup_done then
        self.encounter:onBattleEnd()
    end

    for _, battler in ipairs(self.party or {}) do
        if battler:getFX("depthfountain_light") then
            battler:removeFX("depthfountain_light")
        end
    end
    for _, enemy in ipairs(self.enemies or {}) do
        local target = enemy.sprite or enemy
        if target:getFX("depthfountain_light") then
            target:removeFX("depthfountain_light")
        end
    end

    local previous_party = self.vesselbound_previous_party
    if previous_party then
        for id, saved in pairs(self.vesselbound_previous_appearance or {}) do
            local chara = Game:getPartyMember(id)
            chara.stat_buffs = saved.buffs
            chara.color = saved.color
            chara.soul_priority = saved.soul_priority
            chara:setHealth(math.min(chara:getHealth(), chara:getStat("health")))
        end
    end
    super.returnToWorld(self)
    if previous_party then
        Game.party = previous_party
        if Game.world then Game.world:spawnSoul() end
    end
end

function Battle:nextTurn()
    super.nextTurn(self)
    if Game.battle ~= self or self.state ~= "ACTIONSELECT" or not self.ember_burn then return end
    local pending = self.ember_burn
    self.ember_burn = nil
    for enemy, burn in pairs(pending) do
        if Game.battle ~= self or self.state ~= "ACTIONSELECT" then break end
        if burn.amount > 0 and not enemy.done_state and not enemy.defeated and not enemy.is_dying and enemy.health > 0 and enemy.parent then
            local sound = enemy:getDamageSound() or "damage"
            if type(sound) == "string" then Assets.stopAndPlaySound(sound) end
            if enemy.id == "redacted" then
                enemy.ember_burn_tick = true
                enemy:hurt(burn.amount, burn.caster, nil, {1, 0.5, 0})
                enemy.ember_burn_tick = nil
            else
                local amount = enemy.scaleIncomingDamage and enemy:scaleIncomingDamage(burn.amount) or burn.amount
                EnemyBattler.hurt(enemy, amount, burn.caster, nil, {1, 0.5, 0})
            end
        end
    end
    if Game.battle == self and self.state == "ACTIONSELECT" and #self:getActiveEnemies() == 0 then
        self:setState("VICTORY")
    end
end

function Battle:spawnSoul(x, y)
    super.spawnSoul(self, x, y)
    if self.soul and self.waves then
        for _, wave in ipairs(self.waves) do
            if (wave.id == "fake_heal" or wave.id == "heal") then
                self.soul.visible = false
                self.soul.active = false
                break
            end
        end
    end
end

return Battle
