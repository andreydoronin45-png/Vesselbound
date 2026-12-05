local Connect, super = Class(Spell, "connect")

function Connect:init()
    super.init(self)
    
    self.name = "Connect"
    
    self.cast_name = nil
    self.color = {1,0,0}
    self.cast_anim = "other/connect"

    self.effect = "?"
    
    self.description = "Connect for 3 turns: 2x AT, DF and MAG, triple max HP. Your Vessel recovers afterward."
    
    self.cost = 100

    
    self.target = "ally"

    
    self.tags = {"merge"}
end


function Connect:onCast(user, target)
    local battle = Game.battle
    if not battle or not user or not target then return end
    if user == target then
        user:heal(666)
        return
    end


    if target.connected or target.merciless_shattered then return end
    local cutscene = battle:startCutscene("connect", "connect", user, target)
    if not cutscene then return end
    cutscene:after(function()
        if Game.battle == battle then battle:finishAction() end
       
    end)

    return false
end


return Connect
