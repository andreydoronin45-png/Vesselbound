local spell, super = Class(Spell, "pay_to_heal")

function spell:init()
    super.init(self)

    -- Display name
    self.name = "Pay-To-Heal"
    -- Name displayed when cast (optional)
    self.cast_name = nil

    -- Battle description
    self.effect = "Heal\nEnemy"
    -- Menu description
    self.description = "Heal the enemy, they will be in DEBT to you."

    -- TP cost
    self.cost = 8

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "enemy"

    -- Tags that apply to this spell
    self.tags = {"heal", "debt"}
end

function spell:onCast(user, target)
    local x, y = user:getRelativePos(user.width, user.height/2 - 10, Game.battle)
    local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)

    local blast = green_egg(false, x+43, y+5, tx, ty, function()
        local base_heal = math.ceil(user.chara:getStat("magic") * 5)
        local heal_amount = Game.battle:applyHealBonuses(base_heal, user.chara, target.chara)
        if Game.battle.debt_counter == nil then
            Game.battle.debt_counter = 0
            end
    
            Game.battle.debt_counter = Game.battle.debt_counter + heal_amount
            target:heal(heal_amount)
            Game.battle:finishAction()
    end)

        blast.layer = BATTLE_LAYERS["above_ui"]
        Game.battle:addChild(blast)

    return false
    end


return spell