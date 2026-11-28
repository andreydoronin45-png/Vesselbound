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

return Battle
