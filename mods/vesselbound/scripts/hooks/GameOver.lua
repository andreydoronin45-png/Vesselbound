local GameOver, super = HookSystem.hookScript(GameOver)

function GameOver:restartRedactedBattle()
    local enc_id = Game.redacted_encounter_id
    if not enc_id then return end

    for _, member in ipairs(Game.party) do
        member:setHealth(member:getStat("health"))
    end
    Game:setTension(0, true)

    if self.music then
        self.music:stop()
    end

    if Game.battle then
        Game.battle:remove()
        Game.battle = nil
    end

    -- Убираем экран смерти
    self:remove()
    if Game.gameover == self then
        Game.gameover = nil
    end

    -- Возвращаем на сцену мир и фейдер, которые удалил Game:gameOver()
    if Game.world and not Game.world.parent then
        Game.stage:addChild(Game.world)
    end
    if Game.fader then
        if not Game.fader.parent then
            Game.stage:addChild(Game.fader)
        end
        Game.fader.alpha = 0
    end

    Game.state = "OVERWORLD"
    Game.skip_redacted_intro = true

    Game:encounter(enc_id, false)

    -- Передаём 0 вторым аргументом, чтобы Game:setBorder вызвал Kristal.showBorder(0)
    -- даже если ID рамки ("exiled_kingdom") совпадает с предыдущим
    Game:setBorder("exiled_kingdom", 0)
end

function GameOver:update()
    if Game.redacted_encounter_id and self.current_stage == 10 then
        local target_timer = Game:isLight() and 80 or (Game:getConfig("oldGameOver") and Game.died_once and 40) or 120
        if (self.timer + DTMULT) >= target_timer then
            if Game:getConfig("oldGameOver") and not Game:isLight() then
                Game.died_once = true
            end
            self:restartRedactedBattle()
            return
        end
    end

    if Game.redacted_encounter_id and (self.timer >= 80) and (self.timer < 150) then
        if Input.pressed("confirm") and (self.skipping + 1 >= 4) then
            self:restartRedactedBattle()
            return
        end
    end

    super.update(self)
end

return GameOver
