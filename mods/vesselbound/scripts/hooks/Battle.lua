local Battle, super = HookSystem.hookScript(Battle)

function Battle:init()
    super.init(self)
    self.awesomenessdone = false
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

function Battle:returnToWorld()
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
        Game.world:spawnSoul()
    end
end

function Battle:nextTurn()
    super.nextTurn(self)
    if self.state ~= "ACTIONSELECT" or not self.ember_burn then
        return
    end
    local pending = self.ember_burn
    self.ember_burn = nil
    for enemy, amount in pairs(pending) do
        if amount > 0 and not enemy.defeated and enemy.health > 0 and enemy.parent then
            enemy.health = math.max(0, enemy.health - amount)
            enemy:statusMessage("damage", amount, {1, 0.5, 0})
            local sound = enemy:getDamageSound() or "damage"
            if type(sound) == "string" then
                Assets.stopAndPlaySound(sound)
            end
            enemy:checkHealth(nil, amount, nil)
        end
    end
end

function Battle:spawnSoul(x, y)
    super.spawnSoul(self, x, y)
    if self.soul and self.waves then
        for _, wave in ipairs(self.waves) do
            if wave.id == "fake_heal" or wave.id == "heal" then
                self.soul.visible = false
                self.soul.active = false
                break
            end
        end
    end
end

function Battle:onGameOver()
    local is_redacted_fight = (self:getEnemyBattler("redacted") ~= nil)
    local enc_id = self.encounter and self.encounter.id

    super.onGameOver(self)

    if is_redacted_fight and Game.gameover and enc_id then
        Game.gameover.redacted_encounter_id = enc_id
    end
end

return Battle
