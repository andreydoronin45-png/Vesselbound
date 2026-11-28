local spell, super = Class(Spell, "healing_egg")

function spell:init()
    super.init(self)

    -- Display name
    self.name = "Healing Egg"
    -- Name displayed when cast (optional)
    self.cast_name = nil

    -- Battle description
    self.effect = "Heal\nOvertime"
    -- Menu description
    self.description = "Cook an eggy meal for your ally, healing them slowly each turn"

    -- TP cost
    self.cost = 16

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "ally"

    -- Tags that apply to this spell
    self.tags = {"heal"}
end

function spell:onCast(user, target)

    local x, y = user:getRelativePos(user.width, user.height/2 - 10, Game.battle)
    local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)
    
    local blast = green_egg(false, x+43, y+5, tx, ty, function()
        local duration = 3 --this is the regen, so 1 big heal then 3 turns of regen
        local _, yellowhat_count = user.chara:checkArmor("yellowhat")
        local base_heal = (user.chara:getStat("magic") * 12 * (1 + (yellowhat_count*0.2)))
        local heal_amount = math.ceil(Game.battle:applyHealBonuses(base_heal, user.chara, target.chara))

        target:heal(heal_amount/2)
        target:addRegen(heal_amount/4, duration, target)
        Game.battle:finishAction()
    end)

    blast.layer = BATTLE_LAYERS["above_ui"]
    Game.battle:addChild(blast)

    return false
    end

return spell