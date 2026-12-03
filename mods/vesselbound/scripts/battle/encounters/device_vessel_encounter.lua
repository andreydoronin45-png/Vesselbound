local DeviceVesselEncounter, super = Class(Encounter)

function DeviceVesselEncounter:init()
    super.init(self)

    self:addEnemy("device_vessel", 500, 240)

    self.background = false

    self.text = "* The vessel is already here. It has been waiting."

    self.music = "vesslealmgam"
	
    self.previous_border = Game:getBorder()
    Game:setBorder("meat_factory")
    Game.battle:addChild(meat_bg())

end

function DeviceVesselEncounter:onBattleEnd()
    super.onBattleEnd(self)
    
    local map_border = self.previous_border or (Game.world and Game.world.map and Game.world.map.border) or "simple"
    Game:setBorder(map_border)
end

return DeviceVesselEncounter
