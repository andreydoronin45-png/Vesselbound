local Redacted, super = Class(EnemyBattler)

function Redacted:init()
    super.init(self)

    if not Game._redacted_tp_hooked then
        Game._redacted_tp_hooked = true
        local old_giveTension = Game.giveTension
        function Game:giveTension(amount, dont_clamp)
            if Game.battle and Game.battle:getEnemyBattler("redacted") then
                if Game.battle.state == "ATTACKING" and amount > 0 then
                    amount = MathUtils.randomInt(1, 2)
                elseif Game.battle.state == "DEFENDING" and amount > 0 then
                    amount = amount * 0.15
                end
            end
            return old_giveTension(self, amount, dont_clamp)
        end
    end



    self.base_name = "[ R E D A C T E D ]"
    self.name = self.base_name

    self.glitch_chars = "!@#$%^&*?"

    self.base_original_chance = 0.50
    self.base_min_speed = 0.04
    self.base_max_speed = 0.16
	
    self.disable_mercy = false
    self.mercy_locked = false
    self.mercy_step = 0

    self.spared_original_chance = 1.0
    self.spared_min_speed = 0.35
    self.spared_max_speed = 0.80

    self.font_timers = {}
    self.current_chars = {}

    for i = 1, #self.base_name do
        self.font_timers[i] = MathUtils.random(self.base_min_speed, self.base_max_speed)
        self.current_chars[i] = self.base_name:sub(i, i)
    end

    self:setActor("redacted")

    self.max_health = 4000
    self.health = 4000

    self.attack = 8
    self.defense = 15
    self.tired_percentage = 0
    self.low_health_percentage = 0

    self.disable_mercy = false

    self.firstwave = "toriel_fire"

    self.waves = {
        "toriel_fire",
        "fire_ramb",
        "fire_vortex",
        "fire_closing",
        "fire_rain",
        "fire_alert",
        "fire_enlarge",
        "fake_heal"
    }

    self.waves2 = {
        "wobbly",
        "shard",
        "crying",
        "fake_heal"
    }

    self.waves3 = {
        "fake_heal"
    }

    self.check = "* TEST"
end

function Redacted:update()
    super.update(self)

    local mercy_ratio = MathUtils.clamp((self.mercy or 0) / 100, 0, 1)

    local current_chance = MathUtils.lerp(self.base_original_chance, self.spared_original_chance, mercy_ratio)
    local current_min_speed = MathUtils.lerp(self.base_min_speed, self.spared_min_speed, mercy_ratio)
    local current_max_speed = MathUtils.lerp(self.base_max_speed, self.spared_max_speed, mercy_ratio)

    local changed = false

    for i = 1, #self.base_name do
        if self.base_name:sub(i, i) ~= " " then
            self.font_timers[i] = self.font_timers[i] - DT

            if self.font_timers[i] <= 0 then
                if MathUtils.random() < current_chance then
                    self.current_chars[i] = self.base_name:sub(i, i)
                else
                    local rand_idx = MathUtils.randomInt(1, #self.glitch_chars)
                    self.current_chars[i] = self.glitch_chars:sub(rand_idx, rand_idx)
                end

                self.font_timers[i] = MathUtils.random(current_min_speed, current_max_speed)
                changed = true
            end
        end
    end

    if changed then
        self.name = table.concat(self.current_chars)
    end
end

function Redacted:lockMercy()
    if not self.mercy_locked then
        self.mercy_locked = true
        self.mercy = 0
        self.mercy_step = -1
        self.disable_mercy = true
        if Game.battle then
            self:removeXAction("ralsei", "Confess")
            self:removeXAction("ralsei", "Remember")
            self:removeXAction("ralsei", "Accept")
            self:removeXAction("ralsei", "Let Go")
        end
        self.dialogue_override = "[voice:snd_ralsei_x]Fire...?\nSo you chose\nthe path of\nashes."
    end
end

function Redacted:hurt(amount, battler, on_defeat, color, options)
    local is_regular_attack = false

    if Game.battle then
        if Game.battle.state == "ATTACKING" then
            is_regular_attack = true
        elseif battler then
            local action = Game.battle:getActionBy(battler)
            if action and action.action == "ATTACK" then
                is_regular_attack = true
            end
        end
    end

    if is_regular_attack then
        amount = 0
    elseif amount > 0 then
        amount = math.ceil(amount * 5)
        self:lockMercy()
    end

    super.hurt(self, amount, battler, on_defeat, color, options)
end




function Redacted:onDodge(battler, attacked)
    local start_x = self.x
    Game.battle.timer:tween(0.15, self, {x = start_x + 45}, "out-quad", function()
        Game.battle.timer:after(0.9, function()
            Game.battle.timer:tween(0.35, self, {x = start_x}, "in-out-quad")
        end)
    end)
end

function Redacted:removeXAction(party_id, action_name)
    if not (Game.battle and Game.battle.xactions) then return end
    for i = #Game.battle.xactions, 1, -1 do
        local xact = Game.battle.xactions[i]
        if xact.party == party_id and xact.name == action_name then
            table.remove(Game.battle.xactions, i)
        end
    end
end

function Redacted:resetMercyProgress()
    if (self.mercy_step or 0) > 0 or (self.mercy or 0) > 0 then
        self.mercy = 0
        self.mercy_step = 0
        if Game.battle then
            self:removeXAction("ralsei", "Remember")
            self:removeXAction("ralsei", "Accept")
            self:removeXAction("ralsei", "Let Go")
            self:removeXAction("ralsei", "Confess")
            Game.battle:registerXAction("ralsei", "Confess", "Face the\ntruth", 25)
        end
        self.dialogue_override = "[voice:snd_ralsei_x]Still clinging\nto violence?\nHow\npredictable."
    end
end

function Redacted:onAct(battler, name)
    if name == "Confess" and battler.chara.id == "ralsei" then
        self:addMercy(25)
        self.mercy_step = 1
        self:removeXAction("ralsei", "Confess")
        Game.battle:registerXAction("ralsei", "Remember", "Recall the\nempty hall", 50)

        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* I knew from the very beginning...", "down", "ralsei")
            cutscene:text("* I knew what sealing the Grand Fountain would do to us.", "down_alt", "ralsei")
            cutscene:battlerText(self, "[voice:snd_ralsei_x]So you\nfinally stop\npretending?")
            cutscene:battlerText(self, "[voice:snd_ralsei_x]You smiled\nand called it\nhope while\nhiding the\nend.")
            cutscene:text("* The static around the figure slowed down slightly.")
        end)
        return

    elseif name == "Remember" and battler.chara.id == "ralsei" then
        self:addMercy(25)
        self.mercy_step = 2
        self:removeXAction("ralsei", "Remember")
        Game.battle:registerXAction("ralsei", "Accept", "Embrace your\nown shadow", 75)

        local player_name = Game.save_name or "Vessel"

        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* Everyone is turned to stone...", "frown", "ralsei")
            cutscene:text("* Kris... Susie... " .. player_name .. "... they're all gone.", "down_alt", "ralsei")
            cutscene:text("* Only cold ash is left in the dark.", "down", "ralsei")
            cutscene:battlerText(self, "[voice:snd_ralsei_x]Memories\nwon't bring\nCastle Town\nback.")
            cutscene:battlerText(self, "[voice:snd_ralsei_x]Look at the\nfloor. Even\nthe light\nforgot their\nnames.")
            cutscene:text("* Guilt weighed heavy, yet Ralsei did not look away.")
        end)
        return

    elseif name == "Accept" and battler.chara.id == "ralsei" then
        self:addMercy(25)
        self.mercy_step = 3
        self:removeXAction("ralsei", "Accept")
        Game.battle:registerXAction("ralsei", "Let Go", "Pass on the\nprophecy", 100)

        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* A Darkner isn't meant to outlive the dark...", "pleading_closed", "ralsei")
            cutscene:text("* If the prophecy demands a prince... then take my place.", "down_smile", "ralsei")
            cutscene:battlerText(self, "[voice:snd_ralsei_x]You know\nwhat happens\nif you let\ngo...")
            cutscene:battlerText(self, "[voice:snd_ralsei_x]You cease\nto exist.\nNothing of\nyou remains.")
            cutscene:text("* The figure lowered its head in quiet recognition.")
        end)
        return

    elseif name == "Let Go" and battler.chara.id == "ralsei" then
        self:addMercy(25)
        self.mercy_step = 4
        self.wave_override = "hyper_goner"
        self:removeXAction("ralsei", "Let Go")

        Game.battle:startActCutscene(function(cutscene)
            cutscene:text("* I know. And I'm ready.", "smile_b", "ralsei")
            cutscene:text("* Take everything I know... and guide them better than I did.", "pleading_closed", "ralsei")
            cutscene:battlerText(self, "[voice:snd_ralsei_x]...Then let\nthe cycle\nbegin anew.")
            cutscene:battlerText(self, "[voice:snd_ralsei_x]Show me\nyour resolve\none last\ntime.")
            cutscene:text("* Ralsei offered his scarf and everything he knew.")
            if Game.battle and Game.battle.music then
                Game.battle.music:fade(0, 0.8)
            end
            cutscene:text("[speed:0.35]* [ R E D A C T E D ] quietly chants a spell\nfamiliar to you...")
        end)
        return

    elseif name == "Standard" then
        return {
            "* Ralsei did [color:yellow]R-Action![color:reset]",
            "* But he doesn't know how to\nact for himself."
        }
    end
    return super.onAct(self, battler, name)
end




function Redacted:getEnemyDialogue()
    if self.dialogue_override then
        local dialogue = self.dialogue_override
        self.dialogue_override = nil
        return dialogue
    end

    if not self.mercy_locked then
        return nil
    end

    local p = self.phase or 1
    local pool = {}

    if p <= 1 then
        pool = {
            "The Grand\nFountain is\ngone...",
            "The dark\nkingdom must\nbe sealed.\nJust as\nwritten.",
            "You helped\nthem seal\nyour own\nexistence."
        }
    elseif p <= 10 then
        pool = {
            "Every fountain\nyou sealed\nbrought you\ncloser to\nnothing.",
            "A prince of\na sealed\nkingdom.\nRuling over\nstone.",
            "They never\ncame to save\nCastle Town.\nOnly to\nseal it.",
            "You smiled\nwhile leading\nthem to your\nown grave."
        }
    elseif p <= 25 then
        pool = {
            "Even if the\ncycle starts\nover... the\ndark kingdom\nmust be sealed.",
            "We are just\nshadows\nborrowing time\nbefore the\nseal.",
            "Why cling to\na castle\nmeant to be\nsealed away?",
            "Let go.\nA Darkner has\nno place\nafter the\nend."
        }
    else
        pool = {
            "The prophecy\nis fulfilled.\nWhy are you\nstill breathing?",
            "The dark\nkingdom was\nsealed.\nLet the cycle\nreset."
        }
    end

    local line = TableUtils.pick(pool)
    return "[voice:snd_ralsei_x]" .. line
end


function Redacted:getEncounterText()
    local p = self.phase or 1
    local pool = {}

    if p <= 1 then
        pool = {
            "* The floor where the Grand Fountain\nonce stood no longer shines.",
            "* It recites the final verse:\n\"The dark kingdom must be sealed.\""
        }
    elseif p <= 10 then
        pool = {
            "* Cold ashes drift through the\nempty halls of Castle Town.",
            "* Every word reminds you of what\nyou hid from them all along.",
            "* You remember the glowing floor,\nand the silence that followed."
        }
    elseif p <= 25 then
        pool = {
            "* Tears fall from its eyes, yet\nits voice remains hollow and certain.",
            "* Even in a new cycle, the Grand\nFountain's fate will stay the same.",
            "* Two spawns of the dark, trapped\nin a kingdom meant to be sealed."
        }
    else
        pool = {
            "* Nothing remains in the castle\nexcept the two of you."
        }
    end

    return TableUtils.pick(pool)
end

function Redacted:getNextWaves()
    self.phase = (self.phase or 0) + 1
    if self.wave_override then
        local wave = self.wave_override
        self.wave_override = nil
        return {wave}
    elseif self.phase > 1 and self.phase <= 10 then
        return self.waves
    elseif self.phase > 10 and self.phase <= 25 then
        return self.waves2
    elseif self.phase > 25 then
        local all_waves = {}
        for _, w in ipairs(self.waves) do
            table.insert(all_waves, w)
        end
        for _, w in ipairs(self.waves2) do
            table.insert(all_waves, w)
        end
        for _, w in ipairs(self.waves3) do
            table.insert(all_waves, w)
        end
        return all_waves
    end
    return {self.firstwave}
end

function Redacted:selectWave()
    local waves = self:getNextWaves()
    if waves and #waves > 0 then
        if (self.phase or 1) > 1 and self.health < self.max_health and self.previouswave ~= "heal" then
            local missing_ratio = MathUtils.clamp(1 - (self.health / self.max_health), 0, 1)
            local heal_chance = MathUtils.lerp(0.04, 0.35, missing_ratio)

            if MathUtils.random() < heal_chance then
                self.previouswave = "heal"
                self.selected_wave = "heal"
                return "heal"
            end
        end

        while true do
            local wave = TableUtils.pick(waves)

            if wave ~= self.previouswave or #waves <= 1 then
                self.previouswave = wave
                self.selected_wave = wave
                return wave
            end
        end
    end
end


function Redacted:getHealthDisplay()
    return "???"
end

return Redacted