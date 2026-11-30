local spell, super = Class(Spell, "bake_cake")

function spell:init()
    super.init(self)

    
    self.name = "BakeCake"
    
    self.cast_name = nil
    self.color = {0, 1, 1}

    
    self.effect = "Heal\nAll"

    
    self.description = "apply a heal over time for 3 turns for the team"

    
    self.cost = 64

    
    self.target = "party"

    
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
