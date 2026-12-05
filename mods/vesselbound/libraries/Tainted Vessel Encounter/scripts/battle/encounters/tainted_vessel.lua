local Encounter1, super = Class(Encounter)
function Encounter1:init()
    super.init(self)
    self.text = "* A Tainted Vessel shambles off the line!"
    self.music = "vesslealmgam"
    self:addEnemy("tainted_vessel", 520, 240)
end
return Encounter1
