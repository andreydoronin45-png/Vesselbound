local DeviceVesselEncounter, super = Class(Encounter)

function DeviceVesselEncounter:init()
    super.init(self)

    self:addEnemy("device_vessel", 500, 240)

    self.background = false

    self.text = "* The vessel is already here. It has been waiting."

    self.music = "vesslealmgam"
    Game.battle:addChild(meat_bg())

end

return DeviceVesselEncounter