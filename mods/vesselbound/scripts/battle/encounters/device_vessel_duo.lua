local DeviceVesselDuo, super = Class(Encounter)

function DeviceVesselDuo:init()
    super.init(self)

    self:addEnemy("device_vessel", 450, 240)
    self:addEnemy("device_vessel", 555, 240)

    self.background = false
    self.text = "* Two vessels stand before you."
    self.music = "vesslealmgam"

    self.previous_border = Game:getBorder()
    Game:setBorder("meat_factory")
    Game.battle:addChild(meat_bg())
end

function DeviceVesselDuo:onBattleEnd()
    super.onBattleEnd(self)
    local map_border = self.previous_border or (Game.world and Game.world.map and Game.world.map.border) or "simple"
    Game:setBorder(map_border)
end

return DeviceVesselDuo
