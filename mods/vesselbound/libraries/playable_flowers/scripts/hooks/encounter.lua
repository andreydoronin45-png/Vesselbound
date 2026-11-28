local Encounter, super = HookSystem.hookScript(Encounter)


function Encounter:createSoul(x, y, color)
    local battle = Game.battle
    local aqua_soul_turn_end = battle.aqua_soul_turn_end or 0
    local turn_count = battle.turn_count or 0

    if aqua_soul_turn_end > turn_count then
        return aqua_soul(x, y, color)
    else
        return super.createSoul(self, x, y, color)
    end
end
return Encounter