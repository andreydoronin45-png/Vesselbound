local Spell, super = HookSystem.hookScript(Spell)


function Spell:getTPCost(chara)
    local cost = super.getTPCost(self, chara)
    local battler = Game.battle and chara and Game.battle:getPartyBattler(chara.id)
    if battler and battler.connected then
        cost = MathUtils.round(cost / 2)
    end
    return cost

end

return Spell