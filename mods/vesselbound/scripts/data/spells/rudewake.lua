local spell, super = Class(Spell, "rudewake")

function spell:init()
    super.init(self)
    self.name = "RudeWake"
    self.cast_name = "RudeWake"
    self.effect = "Revive\nally"
    self.description = "Revives a fallen ally with a magically charged slap."
    self.cost = 60
    self.target = "ally"
    self.tags = {"heal", "rude"}
end

function spell:canRevive(target)
    return target and target.is_down and target.chara:getHealth() <= 0
        and not target.merciless_shattered and not target.usedup
        and target.chara:getStat("health") > 0
end

function spell:isUsable(chara)
    local battle = Game.battle
    if not battle or not battle.encounter.knightmare_revival_actions then return false end
    for _, target in ipairs(battle.party) do
        if self:canRevive(target) then return true end
    end
    return false
end

function spell:getCastMessage(user, target)
    return "* " .. user.chara:getName() .. " cast RudeWake!"
end

function spell:onStart(user, target)
    local battle = Game.battle
    battle:battleText(self:getCastMessage(user, target), function()
        user:setAnimation(self:getCastAnimation(), function()
            if Game.battle ~= battle then return end
            battle:clearActionIcon(user)
            if self:onCast(user, target) then
                battle:finishActionBy(user)
            end
        end)
    end)
end

function spell:onCast(user, target)
    local battle = Game.battle
    if not self:canRevive(target) then
        return true
    end

    local line = "HEY, DUMBASS! GET UP!"
    if target.chara.id == "ralsei" then
        line = "C'MON, FLUFFY BOY!\nWE AIN'T DONE YET!"
    end
    battle.battle_ui.encounter_text:setFace("susie/intense_angry")
    battle:battleText("[voice:susie]* " .. line, function()
        if Game.battle == battle then
            self:performSlap(user, target)
        end
    end)
    return false
end

function spell:performSlap(user, target)
    local battle = Game.battle
    if not self:canRevive(target) then
        battle:markAsFinished(battle:getActionBy(user))
        return
    end
    user:setAnimation("battle/rude_wake")
    Assets.playSound("rudewake_smallswing")
    Assets.playSound("rudebuster_hit")
    Assets.playSound("rudewake_damage", 0.94)
    local x, y = target:getRelativePos(target.width / 2, target.height / 2, battle)
    for i = 1, 8 do
        local burst = RudeBusterBurst(false, x, y, math.rad(45 + (i - 1) * 90), i > 4, 25)
        burst.layer = BATTLE_LAYERS["above_ui"] + 0.01 * i
        battle:addChild(burst)
    end
    target:shake(5, 0, 1, 1/30, true)

    battle.timer:after(15/30, function()
        if Game.battle ~= battle then return end
        if self:canRevive(target) then
            local hp = math.max(1, math.floor(target.chara:getStat("health") / 2))
            target.chara:setHealth(0)
            target:heal(hp)
        end
        user:setAnimation("battle/idle")
        battle:finishActionBy(user)
    end)
end

return spell
