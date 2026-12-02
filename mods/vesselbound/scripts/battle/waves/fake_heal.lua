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

    local display_name = enemy.base_name or enemy.name

    -- Переводим врага в анимацию каста
    enemy:setAnimation("spellcast")
    Assets.stopAndPlaySound("spellcast")

    Game.battle:battleText("* " .. display_name .. " cast HEAL PRAYER!", function()
        if self.finished then return end

        -- Звук ошибки и возврат в обычную стойку
        Assets.stopAndPlaySound("error")
        enemy:setAnimation("idle")

        self.timer:after(0.6, function()
            if not self.finished then
                Game.battle:battleText("* But nobody was healed...", function()
                    self:setFinished()
                end)
            end
        end)
    end)
end

function FakeHeal:onEnd()
    self.timer:clear()
    local _, enemy = next(Game.battle:getActiveEnemies())
    if enemy then
        enemy:setAnimation("idle")
    end
    if Game.battle.soul then
        Game.battle.soul:remove()
        Game.battle.soul = nil
    end
end

return FakeHeal
