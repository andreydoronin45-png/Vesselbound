local Connect, super = Class(Spell, "connect")

function Connect:init()
    super.init(self)
    
    self.name = "Connect"
    
    self.cast_name = nil
    self.color = {1,0,0}
    self.cast_anim = "other/connect"

    self.effect = "?"
    
    self.description = "Connect your SOUL to an ally, doubling their stats. this will TERMINATE your Vessel."
    
    self.cost = 100

    
    self.target = "ally"

    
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
       
    end)

    return false
end


return Connect