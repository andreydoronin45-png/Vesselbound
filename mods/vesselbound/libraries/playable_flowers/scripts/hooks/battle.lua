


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
    if not Game.battle or self.cutscene or self.state == "TRANSITIONOUT" then return end
    for _, battler in ipairs(self.party) do
        if battler.connected and battler.chara:getHealth() > 0 then
            battler.connected_drain_timer = (battler.connected_drain_timer or 0) + DTMULT / 30
            while battler.connected_drain_timer >= 0.5 and battler.connected do
                battler.connected_drain_timer = battler.connected_drain_timer - 0.5
                if Game:getTension() >= 1 then
                    Game:setTension(Game:getTension() - 1)
                else
                    Game:setTension(0)
                    battler.chara:setHealth(battler.chara:getHealth() - 1)
                    battler:checkHealth(false)
                    if battler.chara:getHealth() <= 0 then break end
                end
            end
        end
    end
end


function Battle:onVictory()
    for _, battler in ipairs(self.party) do
        if battler.connected then battler:onDisconnect() end
        if battler.chara.id == "vessel" and battler.usedup then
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




local function disconnectMenuItem(battle)
    local spell = Registry.createSpell("disconnect")
    return {
        name = spell:getName(),
        tp = spell:getTPCost(battle.party[battle.current_selecting].chara),
        unusable = not spell:isUsable(battle.party[battle.current_selecting].chara),
        description = spell:getBattleDescription(),
        color = spell.color,
        data = spell,
        callback = function(menu_item)
            battle.selected_spell = menu_item
            battle:pushAction("SPELL", nil, menu_item)
        end
    }
end

function Battle:addSpellMenuItems(battler)
    super.addSpellMenuItems(self, battler)
    if battler.connected and battler.chara.id ~= "kris" then
        self:addMenuItem(disconnectMenuItem(self))
    end
end



function Battle:setState(state, reason)
    super.setState(self, state, reason)
    if self.state == "MENUSELECT" and self.state_reason == "ACT" and state == "MENUSELECT" and reason == "ACT" then
        local battler = self.party[self.current_selecting]
        if battler and battler.connected and battler.chara.id == "kris" then
            self:addMenuItem(disconnectMenuItem(self))
        end
    end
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





return Battle