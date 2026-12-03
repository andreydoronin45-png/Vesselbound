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

    self.text = {
        "* The vessel tilts its head. It has no mouth to speak with.",
        "* When did you stop being yourself?",
        "* What is your earliest memory?",
        "* It is alive but its eyes hold nothing.",
        "* A living thing, acting without a trace of doubt.",
        "* Do you remember the shape of your own face?",
        "* It points at your chest, then at its own.",
        "* The factory hums. Your thoughts are not your own.",
        "* It has no voice. Somehow, that makes its intent clearer.",
        "* Are you the one in control, or the one being carried?",
        "* The meat remembers what the mind forgets.",
    }

    self.acts = {
        { name = "Check",  description = "Inspect\nenemy." },
        { name = "Flirt",  description = "Say\nsomething\nkind.", actor = "susie" },
        { name = "Insult", description = "Break its\nfocus.",     actor = "susie" },
        { name = "Distract", description = "Team\ntactic.", party = {"susie", "ralsei"} },
    }

    self.waves = {
        "vessel_check",
        "basic",
        "screaming",
    }
    self:registerActFor("susie", "Shake it", "Shake it")
    self:registerActFor("ralsei", "Soothe it", "Soothe it")
end

function DeviceVessel:getXAction(battler)
    local id = battler and battler.chara and battler.chara.id
    if id == "susie" then return "Shake it" end
    if id == "ralsei" then return "Soothe it" end
    return super.getXAction(self, battler)
end

function DeviceVessel:onAct(battler, name)
    local chara = battler.chara
    local chara_id = chara and chara.id or battler.id

    if name == "Check" then
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* DEVICE_VESSEL - ATK 8 DEF 2\n* A living vessel from the meat factory.")
            cutscene:text("* No soul. No mouth... yet it must scream.")
        end)
        return

    elseif name == "Flirt" then
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* You flirted with the Vessel.\n* It tilts its head, confused.")
            self:addMercy(35)
        end)
        return

    elseif name == "Insult" then
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* You insulted the Vessel.\n* Enemies tired.")
            self:setTired(true)
        end)
        return

    elseif name == "Shake it" then
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* Susie grabs the Vessel's arm.")
            cutscene:text("* Hey! Snap out of it! You're freaking me out!", "angry", "susie")
            self:addMercy(15)
        end)
        return

    elseif name == "Soothe it" then
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* Ralsei gently pats the Vessel's head.")
            cutscene:text("* It's okay. You don't have to fight anymore.", "concern", "ralsei")
            self:addMercy(25)
        end)
        return

    elseif name == "Distract" then
        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* Susie waves her arms wildly to get the Vessel's attention.")
            cutscene:text("* HEY! OVER HERE, SCRAPHEAD!", "angry", "susie")
            cutscene:text("* While it's distracted, Ralsei gently taps its shoulder.")
            cutscene:text("* Excuse me... could you please calm down?", "concern", "ralsei")
            cutscene:text("* The Vessel is completely bewildered by the teamwork.", "smirk", "susie")
            self:addMercy(50)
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

    local sprite = self:getActiveSprite()
    if sprite then
        if self.tired then
            self:setAnimation("tired")
        else
            self:setAnimation("idle")
        end
    end
end

function DeviceVessel:onDefeat(damage, battler)
    self:onDefeatFatal(damage, battler)
end

function DeviceVessel:onDefeatFatal(damage, battler)
    if self.done_state or self.defeated then return end
    self.defeated = true
    super.onDefeatFatal(self, damage, battler)
end

return DeviceVessel
