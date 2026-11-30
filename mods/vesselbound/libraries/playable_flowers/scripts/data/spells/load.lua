local spell, super = Class(Spell, "load")

function spell:init()
    super.init(self)

    
    self.name = "LOAD"
    
    self.cast_name = nil
    self.cast_anim = nil

    
    self.effect = "Load\nState"
    self.color = {1,1,0}
    
    self.description = "load the save state of an ally. defaults to saving instead if none" 

    
    self.cost = 64

    
    self.target = "ally"

    
    self.tags = {"buff"}
end

function spell:getCastMessage(user, target)
    local save_number = Game.battle:getPartyIndex(target.chara.id)
    local states = user.chara.savedata.spell_states
    if not states or not states[target.chara.id] then
        return "No save state found for "..target.chara.id..". saving to save state #"..save_number
    end
    return "You loaded save state #"..save_number
end


local function copyTable(data)
    local copy = {}
    for key, value in pairs(data or {}) do
        if type(value) == "table" then
            copy[key] = copyTable(value)
        else
            copy[key] = value
        end
    end
    return copy
end



local function saveState(user, chara)
    local savedata = user.chara.savedata
    savedata.spell_states = savedata.spell_states or {}
    local state = {
        health = chara:getHealth(),
        buffs = copyTable(chara:getStatBuffs()),
        timed_buffs = copyTable(chara.timed_stat_buffs),
    }
    if user.chara:checkWeapon("wired_sword") then
        state.tp = Game:getTension()
    end
    savedata.spell_states[chara.id] = state
    Assets.playSound("save")
end


local function showStateSprite(chara, state_name) 
    local save_number = Game.battle:getPartyIndex(chara.id) 
    local sprite_name = save_number and (save_number.."_"..state_name) or state_name 
    local sprite = Sprite("effects/vessel/"..sprite_name, 8, SCREEN_HEIGHT - 8)

    if save_number >3 then 
        sprite = Sprite("effects/vessel/loaded", 8, SCREEN_HEIGHT - 8) 
    end

    sprite:setOrigin(0, 1) 
    sprite:setScale(0.5, 0.5)
    sprite.layer = BATTLE_LAYERS["above_ui"]
    Game.battle:addChild(sprite)
    Game.battle.timer:after(1.5, function()
        sprite:remove()
    end)
end

function spell:onCast(user, target)
    if user.chara.id ~= "vessel" then 
        user:explode()
        return
    end

    local chara = target.chara
    local states = user.chara.savedata.spell_states
    local state = states and states[chara.id]
    if not state then 
        saveState(user, chara)
        showStateSprite(chara, "saved")
        return
    end



    chara:resetBuffs()
    local buffs = chara:getStatBuffs()
    for stat, amount in pairs(state.buffs) do
        buffs[stat] = amount
    end

    chara.timed_stat_buffs = copyTable(state.timed_buffs)
    if target.chara:getHealth() <= 0 and state.health >0 then
        target:revive()  
    end
    
    target:flash(nil,nil,nil,nil,{1, 1, 0})
    chara:setHealth(state.health)
    if user.chara:checkWeapon("wired_sword") and state.tp and state.tp > Game:getTension() then
        Game:setTension(state.tp)
        Assets.playSound("cardrive", 1.25, 0.8)
    end
    Assets.playSound("save")
    showStateSprite(chara, "loaded")

end

return spell