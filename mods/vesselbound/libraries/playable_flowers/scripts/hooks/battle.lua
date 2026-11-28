---@class Battle : Object
---@field aqua_soul_turn_end number

local Battle, super = HookSystem.hookScript(Battle)

-- Manly_bandana bonus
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

-- Green Debt Simulator + remove Vessel connection
function Battle:onVictory()  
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

----- vessel part:
    for _, battler in ipairs(self.party) do
        if battler.connected then
            battler.chara:resetBuffs()
            battler.chara.color = battler.old_color
            battler.chara:setHealth(math.min(battler.chara:getHealth(), battler.chara:getStat("health")))
            battler.connected = false
        end
    end

    super.onVictory(self)
end


function Battle:powerAct(spell, battler, user, target) --Aqua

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
        -- deltarune inconsistency lol
        name = "Susie"
    else
        name = user_battler.chara:getName() --check this later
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