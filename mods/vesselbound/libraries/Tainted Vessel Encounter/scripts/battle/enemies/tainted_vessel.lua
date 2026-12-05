local TaintedVessel, super = Class(EnemyBattler)

function TaintedVessel:init()
    super.init(self)
    self.name = "Tainted Vessel"
    self:setActor("tainted_vessel")
    self.max_health = 260
    self.health = 260
    self.attack = 7
    self.defense = 1
    self.money = 30
    self.spare_points = 15
    self.waves = { "tainted/grasp", "tainted/crawl", "tainted/drip", "tainted/flick" }
    self.check = "AT 7 DF 1\n* A vessel left too long on the line.\n* It's still looking for its hand."
    self.text = {
        "* The Tainted Vessel sways.",
        "* It reaches for something on the floor.",
        "* The smell of the factory floor.",
        "* It breathes in time with the machines.",
        "* Its hair drips onto the belt.",
    }
    self.low_health_text = "* The Tainted Vessel is coming apart."
    self.dialogue = { "...", "......", "hand", "where", "give it back" }
    self:registerAct("Hand it")
    self:registerAct("Hum")
end

function TaintedVessel:onAct(battler, name)
    if name == "Hand it" then
        self:addMercy(15)
        return "* You pick up the lost hand and give it back.\n* The Tainted Vessel holds it close."
    elseif name == "Hum" then
        self:addMercy(15)
        return "* You hum along with the machines.\n* The Tainted Vessel stops shaking for a moment."
    elseif name == "Standard" then
        self:addMercy(15)
        return "* "..battler.chara:getName().." waved at the Tainted Vessel.\n* It waved back. Slowly."
    end
    return super.onAct(self, battler, name)
end

return TaintedVessel
