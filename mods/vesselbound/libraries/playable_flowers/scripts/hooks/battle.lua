


local Battle, super = HookSystem.hookScript(Battle)


function Battle:createTensionBar() 
    for _, chara in ipairs(Game.party) do
        if chara:checkArmor("manly_bandana") then
            Game.battle.timer:after(0.7, function()
                 Game:giveTension(20)
                 Assets.playSound("cardrive", 0.8, 1.4)
                 end)
        end
    end

    return super.createTensionBar(self)
end


function Battle:update()
    super.update(self)
    if Game.battle ~= self or self.cutscene or self.state == "TRANSITIONOUT" or self.state == "VICTORY" then return end
    for _, battler in ipairs(self.party) do
        if battler.connected and battler.chara:getHealth() > 0 then
            battler.connected_drain_timer = (battler.connected_drain_timer or 0) + DTMULT
            while battler.connected_drain_timer >= 40 and battler.connected do
                -- A lethal drain tick during command selection or an action can
                -- invalidate the selected character or cancel an animation callback.
                -- Keep that tick pending until the next defense phase.
                if Game:getTension() < 1 and battler.chara:getHealth() <= 1
                    and self.state ~= "DEFENDING" then
                    battler.connected_drain_timer = 40
                    break
                end
                battler.connected_drain_timer = battler.connected_drain_timer - 40
                if Game:getTension() >= 1 then
                    Game:setTension(Game:getTension() - 1)
                else
                    Game:setTension(0)
                    battler.chara:setHealth(battler.chara:getHealth() - 1)
                    battler:checkHealth(false)
                    if Game.battle ~= self or self.encounter.merciless_gameover then return end
                    if battler.chara:getHealth() <= 0 then break end
                end
            end
        end
    end
end


function Battle:restoreConnection(battler, announce)
    if not battler or not battler.connected then return end
    battler:onDisconnect()
    local vessel = self:getPartyBattler("vessel")
    if vessel and vessel.chara and vessel.usedup and not vessel.merciless_shattered then
        vessel.usedup = false
        vessel.chara:setHealth(vessel.chara:getStat("health"))
        vessel:checkHealth(false)
    end
    if announce then
        Assets.playSound("break1")
        if vessel and vessel.parent then
            local x, y = vessel:getRelativePos(vessel.width / 2, vessel.height / 2, self)
            local soul = Sprite("effects/vessel/soul", x, y)
            soul.layer = BATTLE_LAYERS["above_battlers"]
            self:addChild(soul)
            local connection = Sprite("effects/vessel/spr_rose", x + 32, y + 30)
            connection:setOrigin(0.5, 0.5)
            connection:setScale(2)
            connection.layer = BATTLE_LAYERS["above_battlers"] + 1
            self:addChild(connection)
            connection:play(1 / 12, false, function()
                if connection.parent then connection:remove() end
            end)
            self.timer:after(0.5, function()
                if soul.parent then soul:remove() end
            end)
        end
    end
end

function Battle:nextTurn()
    for _, battler in ipairs(self.party or {}) do
        if battler.connected and battler.connection_expiry_turn
            and (self.turn_count or 0) + 1 >= battler.connection_expiry_turn then
            self:restoreConnection(battler, true)
        end
    end
    return super.nextTurn(self)
end

function Battle:onVictory()
    local connected_id = "none"
    for _, battler in ipairs(self.party or {}) do
        if battler.connected and battler.chara then
            connected_id = battler.chara.id
            break
        end
    end
    Game:setFlag("knight_connected_chara", connected_id)

    for _, battler in ipairs(self.party) do
        if battler.connected then self:restoreConnection(battler) end
    end
    for _, battler in ipairs(self.party) do
        if battler.chara.id == "vessel" and battler.usedup and not battler.merciless_shattered then
            battler.usedup = false
            battler.chara:setHealth(battler.chara:getStat("health"))
            battler:checkHealth(false)
        end
    end
    for _, battler in ipairs(self.party) do
        battler.usedup = false
    end

    if self.used_violence then
        self.debt_counter = 0
    end

    local debt = self.debt_counter or 0
    self.money = self.money + debt
    self.debt_counter = 0

    if debt > 0 then
        local getVictoryText = self.encounter.getVictoryText
        self.encounter.getVictoryText = function(encounter, text, money, xp)
            text = getVictoryText(encounter, text, money, xp) or text
            return text .. "\n* " .. math.floor(debt) .. " " .. Game:getConfig("darkCurrencyShort") .. " was repaid to Green."
        end

        super.onVictory(self)
        self.encounter.getVictoryText = getVictoryText
        return
    end

    super.onVictory(self)
end

function Battle:powerAct(spell, battler, user, target) 

    local user_battler = self:getPartyBattler(user)
    local user_index = self:getPartyIndex(user)

    assert(battler ~= nil, "Invalid battler for powerAct: " .. tostring(battler))

    if type(spell) == "string" then
        spell = Registry.createSpell(spell)
    end

    local menu_item = {
        data = spell,
        tp = 0
    }

    if target == nil then
        if spell:getTarget() == "ally" then
            target = user_battler
        elseif spell:getTarget() == "party" then
            target = self.party
        elseif spell:getTarget() == "enemy" then
            target = self:getActiveEnemies()[1]
        elseif spell:getTarget() == "enemies" then
            target = self:getActiveEnemies()
        end
    end

    local name = user_battler.chara:getName():upper()
    if name == "SUSIE" then
        
        name = "Susie"
    else
        name = user_battler.chara:getName() 
    end
    
    if battler.chara.id == "aqua" then
        if spell.name ~= "Patience" then
        self:setActText("* Aqua and "..name.." perform a team ACT!", true) 
        end
    else
        self:setActText("* Your SOUL shined its power on\n" .. name .. "!", true)
    end
    

    self.timer:after(7 / 30, function()
        Assets.playSound("boost")
        battler:flash()
        user_battler:flash()
        local bx, by = self:getSoulLocation()
        local soul = Sprite("effects/soulshine", bx + 5.5, by)
        if battler.chara.id == "aqua" then 
            soul:setSprite("effects/aqua/soulshine")
        end
        
        soul:play(1 / 30, false, function() soul:remove() end)
        soul:setOrigin(0.5)
        soul:setScale(2, 2)
        self:addChild(soul)
    end)

    self.timer:after(24 / 30, function()
        self:pushAction("SPELL", target, menu_item, user_index)
        self:markAsFinished(nil, { user })
    end)
end


function Battle:set_aqua_soul(duration)
    self.aqua_soul_turn_end = self.turn_count + duration
end

function Battle:returnToWorld()
    if Game:getFlag("knight_connected_chara") == nil then
        local connected_id = "none"
        for _, battler in ipairs(self.party or {}) do
            if battler.connected and battler.chara then
                connected_id = battler.chara.id
                break
            end
        end
        Game:setFlag("knight_connected_chara", connected_id)
    end

    if self.vesselbound_solo_ralsei and self.encounter
        and not self.encounter.cleanup_done then
        self.encounter:onBattleEnd()
    end

    for _, battler in ipairs(self.party or {}) do
        if battler:getFX("depthfountain_light") then
            battler:removeFX("depthfountain_light")
        end
    end
    for _, enemy in ipairs(self.enemies or {}) do
        local target = enemy.sprite or enemy
        if target:getFX("depthfountain_light") then
            target:removeFX("depthfountain_light")
        end
    end

    local previous_party = self.vesselbound_previous_party
    if previous_party then
        for id, saved in pairs(self.vesselbound_previous_appearance or {}) do
            local chara = Game:getPartyMember(id)
            chara.stat_buffs = saved.buffs
            chara.color = saved.color
            chara.soul_priority = saved.soul_priority
            chara:setHealth(math.min(chara:getHealth(), chara:getStat("health")))
        end
    end
    super.returnToWorld(self)
    if previous_party then
        Game.party = previous_party
        if Game.world then Game.world:spawnSoul() end
    end
end

return Battle
