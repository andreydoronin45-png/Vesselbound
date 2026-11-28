local spell, super = Class(Spell, "save")

function spell:init()
    -- Display name
    self.name = "SAVE"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.cast_anim = nil

    -- Battle description
    self.effect = "Save\nState"
    self.color = {1,1,0}
    -- Menu description
    self.description = "Save the current state of an ally"

    -- TP cost
    self.cost = 32
    self.usable = true

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "ally"

    -- Tags that apply to this spell
    self.tags = {"buff"}
end

function spell:getCastMessage(user, target)
    local save_number = Game.battle:getPartyIndex(target.chara.id)
    return "You saved "..target.chara.id.." to save state #"..save_number
end


local function copyTable(source)
    local copy = {}
    for key, value in pairs(source or {}) do
        if type(value) == "table" then
            copy[key] = copyTable(value)
        else
            copy[key] = value
        end
    end
    return copy
end


function spell:onCast(user, target)
    if user.chara.id ~= "vessel" then --only vessel can have this spell, give a joke animation if someone hacked it
        user:explode()
        return
    end
    -- saving data part:
    local chara = target.chara
    local savedata = user.chara.savedata
    savedata.spell_states = savedata.spell_states or {}
    local state = {
        health = chara:getHealth(),
        buffs = copyTable(chara:getStatBuffs()),
        timed_buffs = copyTable(chara.timed_stat_buffs),
    }
    if user.chara:checkWeapon("wired_sword") then --wired sword saves TP state
        state.tp = Game:getTension()
    end
    savedata.spell_states[chara.id] = state

    -- visual part:
    Assets.playSound("save")

    local save_number = Game.battle:getPartyIndex(chara.id)
    local sprite_name = save_number and (save_number.."_saved") or "saved"
    local sprite = Sprite("effects/vessel/"..sprite_name, 8, SCREEN_HEIGHT - 8) -- (#_saved)

    local save_number = Game.battle:getPartyIndex(chara.id)
    if save_number >3 then 
        sprite = Sprite("effects/vessel/saved", 8, SCREEN_HEIGHT - 8) --generic for bigger parties
    end

    sprite:setOrigin(0, 1) --upper right so its easier to position
    sprite:setScale(0.5,0.5)
    sprite.layer = BATTLE_LAYERS["above_ui"]
    Game.battle:addChild(sprite)
    Game.battle.timer:after(1.5, function()
        sprite:remove()
    end)
end

return spell