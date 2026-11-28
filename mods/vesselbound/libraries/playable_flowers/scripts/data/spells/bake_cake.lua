local spell, super = Class(Spell, "bake_cake")

function spell:init()
    super.init(self)

    -- Display name
    self.name = "BakeCake"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.color = {0, 1, 1}

    -- Battle description
    self.effect = "Heal\nAll"

    -- Menu description
    self.description = "apply a heal over time for 3 turns for the team"

    -- TP cost
    self.cost = 64

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "party"

    -- Tags that apply to this spell
    self.tags = { "heal" }
end


function spell:getCastMessage()
    return "* Aqua & Green baked a cake together!"
end



function spell:onCast(user, target)


    local aqua = Game.battle:getPartyBattler("aqua")

    local cutscene = Game.battle:startCutscene("bake_cake", "bake_cake", aqua, user, target)
    cutscene:after(function()
        Game.battle:finishAction()
        Game.battle:setState("ACTIONS")
    end)

    return false
    
end

return spell
