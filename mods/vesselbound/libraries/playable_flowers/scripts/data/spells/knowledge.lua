local spell, super = Class(Spell, "knowledge")



function spell:init()
    super.init(self)

    -- Display name
    self.name = "Knowledge"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.cast_anim = "battle/spell_k"

    -- Battle description
    self.effect = "buff magic"
    -- Menu description
    self.description = "Share a knowledge with ally, increasing their magic for 4 turns. Stat bonus depends on caster magic"

    -- TP cost
    self.cost = 32

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "ally"

    -- Tags that apply to this spell
    self.tags = {"buff"}
end

function spell:getCastMessage(user, target)
    local _, yellowhat_count = user.chara:checkArmor("yellowhat")
    local number = math.ceil(4 + (user.chara:getStat("magic")/4) * (1+(yellowhat_count*0.2)))
    return "* "..user.chara:getName().." casts "..self:getCastName().."!\n"..target.chara:getName().." MAGIC increased by "..number.."!"
end



function spell:onCast(user, target)
    local _, yellowhat_count = user.chara:checkArmor("yellowhat")
    local bonus = math.ceil(4 + (user.chara:getStat("magic")/4) * (1+(yellowhat_count*0.2)))
    print(bonus)
    target:flash(nil,nil,nil,nil,{1, 0.1, 1}) 

    target.chara:addStatBuff("magic", bonus, bonus*2, 3)
    target:statusMessage("msg", "magic", {200/255,0,1})
    Assets.playSound("spellcast")

    if user.chara:checkWeapon("torn_notebook") then

        local base_heal = math.ceil(user.chara:getStat("magic") * 3 * (1+(yellowhat_count*0.2)))
        local heal_amount = Game.battle:applyHealBonuses(base_heal, user.chara, target.chara)
        target:heal(heal_amount)
    end
end

return spell