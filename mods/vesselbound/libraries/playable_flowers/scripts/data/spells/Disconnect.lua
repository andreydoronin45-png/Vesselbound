local Disconnect, super = Class(Spell, "disconnect")

function Disconnect:init()
    super.init(self)
    self.name = "Disconnect"
    self.color = {1, 0, 0}
    self.cast_anim = "other/connectend"
    self.effect = "Undo CONNECT"
    self.description = "Release the linked ally and restore your Vessel."
    self.cost = 0
    self.target = "none"
    self.tags = {"merge"}
end

function Disconnect:isUsable(chara)
    if not Game.battle or not chara then return false end
    local battler = Game.battle:getPartyBattler(chara.id)
    return battler ~= nil and battler.connected == true
end

function Disconnect:onCast(user)
    
    if not user or not user.connected then return end
    local vessel = Game.battle:getPartyBattler("vessel")
    if not vessel then return end
    local cutscene = Game.battle:startCutscene("connect", "disconnect", vessel, user)
    cutscene:after(function() Game.battle:finishAction() end)
    return false
end

return Disconnect
