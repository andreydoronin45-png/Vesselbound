local Connect, super = Class(Spell, "connect")

function Connect:init()
    super.init(self)
    -- Display name
    self.name = "Connect"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.color = {1,0,0}
    self.cast_anim = "other/connect"

    self.effect = "?"
    -- Menu description
    self.description = "Connect your SOUL to an ally, doubling their stats. this will TERMINATE your Vessel."
    -- TP cost
    self.cost = 100

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "ally"

    -- Tags that apply to this spell
    self.tags = {"merge"}
end


function Connect:onCast(user, target)
    if user == target then
        user:heal(666)
        return
    end


    local cutscene = Game.battle:startCutscene("connect", "connect", user, target)
    cutscene:after(function()
        Game.battle:finishAction()
       -- Game.battle:setState("ACTIONS")
    end)

    return false
end


return Connect