local DeviceVessel, super = Class(EnemyBattler)

function DeviceVessel:init()
    super.init(self)

    self.name = "DEVICE_VESSEL"
    self:setActor("device_vessel")

    self.max_health = 600
    self.health = 600
    self.attack = 8
    self.defense = 2
    self.gold = 20

    self.check = "ATK 8 DEF 2\nA living vessel from the meat factory.\nNo soul. No mouth... yet it must scream."

    self.text = {
        "* The vessel tilts its head. It has no mouth to speak with.",
        "* It is alive but its eyes hold nothing.",
        "* It points at your chest, then at its own.",
        "* A living thing, acting without a trace of doubt.",
        "* It has no voice. Somehow, that makes its intent clearer.",
    }

    self.acts = {
        { name = "Flirt",  description = "Say\nsomething\nkind.", actor = "susie" },
        { name = "Insult", description = "Break its\nfocus.",              actor = "susie" },
        { name = "Wave",   description = "Raise\na hand.",           actor = "susie" },
    }

    self.waves = {
        "vessel_check", 
        "basic",
        "screaming",
    }
end

function DeviceVessel:onAct(battler, name)
    local chara = battler.chara
    local chara_id = chara and chara.id or battler.id

    if name == "Flirt" then
        self:addMercy(35)
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* You flirted with the Vessel.\n* It tilts its head, confused.")
        end)
        return

    elseif name == "Insult" then
        self:setTired(true)

        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* You insulted the Vessel.\n* Enemies tired.")
        end)
        return

    elseif name == "Wave" then
        self:addMercy(10)
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* You waved at the Vessel.\n* It twitches, but does not wave back.")
        end)
        return
    end
    return super.onAct(self, battler, name)
end

function DeviceVessel:onMercy()
    if self.mercy >= 100 then
        self:spare()
        return true
    end
    return false
end

function DeviceVessel:setTired(bool)
    super.setTired(self, bool)

    if self.tired then
        self:setAnimation("tired")
    else
        self:setAnimation("idle")
    end
end

return DeviceVessel