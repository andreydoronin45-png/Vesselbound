local HealWave, super = Class(Wave)

function HealWave:init()
    super.init(self)
    self.time = -1
    self.has_arena = false
    self.has_soul = false
    self.cast_done = false
end

function HealWave:onStart()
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

        -- Звук лечения, эффекты и мгновенный возврат в обычную стойку
        Assets.stopAndPlaySound("power")
        enemy:setAnimation("idle")

        local heal_amount = 220
        enemy:heal(heal_amount)

        local cx, cy = enemy:getRelativePos(enemy.width / 2, enemy.height / 2)

        local burst = HeartBurst(cx, cy, {0, 1, 0})
        Game.battle:addChild(burst)

        for _ = 1, 8 do
            local sx = cx + MathUtils.random(-25, 25)
            local sy = cy + MathUtils.random(-25, 25)
            local sparkle = HealSparkle(sx, sy)
            sparkle.layer = BATTLE_LAYERS["above_battlers"]
            Game.battle:addChild(sparkle)
        end

        self.timer:after(1.1, function()
            if not self.finished then
                self:setFinished()
            end
        end)
    end)
end

function HealWave:onEnd()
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

return HealWave
