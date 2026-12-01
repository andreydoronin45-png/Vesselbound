local FakeHeal, super = Class(Wave)

function FakeHeal:init()
    super.init(self)
    self.time = -1
    self.has_arena = false
    self.has_soul = false
end

function FakeHeal:beforeStart()
    if Game.battle.soul then
        Game.battle.soul.visible = false
        Game.battle.soul.active = false
    end
end

function FakeHeal:onStart()
    if Game.battle.soul then
        Game.battle.soul.visible = false
        Game.battle.soul.active = false
    end

    local _, enemy = next(Game.battle:getActiveEnemies())
    if not enemy then
        self:setFinished()
        return
    end

    Assets.playSound("spellcast")

    self.timer:after(0.5, function()
        Assets.stopAndPlaySound("power")

        for _ = 1, 10 do
            local sparkle = HealSparkle(
                enemy.x + love.math.random(-enemy.width / 2, enemy.width / 2),
                enemy.y - love.math.random(0, enemy.height)
            )
            sparkle.layer = BATTLE_LAYERS["above_battlers"] or 500
            Game.battle:addChild(sparkle)
        end
    end)

    self.timer:after(1.2, function()
        Game.battle:battleText("* But nobody was healed...", function()
            self:setFinished()
        end)
    end)
end

function FakeHeal:update()
    super.update(self)
    if Game.battle.soul then
        Game.battle.soul.visible = false
        Game.battle.soul.active = false
    end
end

function FakeHeal:onEnd()
    if Game.battle.soul then
        Game.battle.soul:remove()
        Game.battle.soul = nil
    end
end

return FakeHeal
