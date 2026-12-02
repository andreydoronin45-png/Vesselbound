local FakeHeal, super = Class(Wave)

function FakeHeal:init()
    super.init(self)
    self.time = -1
    self.has_arena = false
    self.has_soul = false
    self.cast_done = false
end

function FakeHeal:onStart()
    if self.cast_done then return end
    self.cast_done = true

    local _, enemy = next(Game.battle:getActiveEnemies())
    if not enemy then
        self:setFinished()
        return
    end

    Assets.stopAndPlaySound("spellcast")

    self.timer:after(0.5, function()
        if not self.finished then
            Assets.stopAndPlaySound("error")
        end
    end)

    self.timer:after(1.2, function()
        if not self.finished then
            Game.battle:battleText("* But nobody was healed...", function()
                self:setFinished()
            end)
        end
    end)
end

function FakeHeal:onEnd()
    self.timer:clear()
    if Game.battle.soul then
        Game.battle.soul:remove()
        Game.battle.soul = nil
    end
end

return FakeHeal
