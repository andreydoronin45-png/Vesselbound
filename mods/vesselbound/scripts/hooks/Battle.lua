local Battle, super = HookSystem.hookScript(Battle)

function Battle:createPartyBattlers()
    if Game.vesselbound_pending_party then
        Game.party = Game.vesselbound_pending_party
    end
    return super.createPartyBattlers(self)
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

return Battle
