return {
    bake_cake = function(cutscene, actor, caster, target)
    local caster_x, caster_y = caster:getPosition()
    local actor_x, actor_y = actor:getPosition()

    --caster:setAnimation("hide")
    caster.visible = false
    actor:setAnimation("team/cake")
    actor:setPosition(caster_x, caster_y)
    

    cutscene:wait(2)
    
    caster.visible = true
    caster:setAnimation("battle/idle")
    actor:setAnimation("battle/idle")
    actor:setPosition(actor_x, actor_y)

    local _, yellowhat_count = caster.chara:checkArmor("yellowhat")
    local base_heal = (caster.chara:getStat("magic") * 12 * (1 + (yellowhat_count*0.2)))
    local heal_amount = math.ceil(Game.battle:applyHealBonuses(base_heal, caster.chara, target.chara))

    for _, battler in ipairs(target) do
        local heal_amount = Game.battle:applyHealBonuses(base_heal, caster.chara, battler.chara)

        battler:heal(heal_amount/2)
        battler:addRegen(heal_amount/4, 3, battler)
    end
    

    end
}