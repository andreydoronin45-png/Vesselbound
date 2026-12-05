local Encounter2, super = Class(Encounter)
function Encounter2:init()
    super.init(self)
    self.text = "* Two Tainted Vessels block the walkway."
    self.music = "vesslealmgam"
    self:addEnemy("tainted_vessel", 500, 180)
    self:addEnemy("tainted_vessel", 540, 300)
end
return Encounter2
