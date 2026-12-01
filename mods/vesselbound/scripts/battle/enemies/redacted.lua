local Redacted, super = Class(EnemyBattler)

function Redacted:init()
    super.init(self)


    self.name = "[REDACTED]"
    self:setActor("redacted")


    self.max_health = 180
    self.health = 180

    self.attack = 10

    self.defense = 35
    self.tired_percentage = 0
    self.low_health_percentage = 0

    self.disable_mercy = true

    self.firstwave = "toriel_fire"

    self.waves = {
        "toriel_fire",
        "fire_ramb",
        "fire_vortex",
        "fire_closing",
        "fire_rain",
        "fire_alert",
        "fire_enlarge"
    }

    self.waves2 = {
        "wobbly",
        "shard",
        "crying"
    }

    self.waves3 = {

    }


  
    self.check = "* TEST"


end

function Redacted:onAct(battler, name)
    if name == "Standard" then --X-Action
        return {"* Ralsei did [color:yellow]R-Action![color:reset]", "* But he doesn't know how to\nact for himself."}
    end
    return super.onAct(self, battler, name)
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
    end
    return {self.firstwave}
end

function Redacted:selectWave()
    local waves = self:getNextWaves()
    if waves and #waves > 0 then
        while true do
            local wave = TableUtils.pick(waves)

            if wave ~= self.previouswave or #waves == 1 then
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