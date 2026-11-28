local spell, super = Class(Spell, "perseverance")



function spell:init()
    super.init(self)

    -- Display name
    self.name = "Perseverance"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.color = {200/255, 0, 1}

    -- Battle description
    self.effect = "Party\nPERSIST"
    -- Menu description
    self.description = "With every inch of your power. the party will PERSEVERE during the next attack"

    -- TP cost
    self.cost = 84

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "party"

    -- Tags that apply to this spell
    self.tags = {"buff"}
end

function spell:getCastMessage(user, target)
    return "* "..user.chara:getName().." casts "..self:getCastName().."!\nthe party will withstand the next attack!"
end


   
function spell:onCast(user, target)
     local function createParticle(x, y)
        local sprite = Sprite("effects/seth/seth_soul_purple", x, y)
        sprite:setOrigin(0.5 , 0.5)
        sprite:setScale(1)
        sprite.layer = BATTLE_LAYERS["above_battlers"]
        Game.battle:addChild(sprite)
        sprite:play(1/12, false)
        return sprite
    end

    local spell_finished = false
    local anim_finished = false    
    local sprite_s = {}
    local function finishAnim()
        anim_finished = true
        if spell_finished then
            Game.battle:finishAction()
        end
    end

    if not user:setAnimation("battle/spell_ult", finishAnim) then
        anim_finished = false
        user:setAnimation("battle/spell1", finishAnim)
    end
    Game.battle.timer:after(0.9, function()
        Assets.playSound("power")
        for _, battler in ipairs(target) do
            battler:flash(nil,nil,nil,nil,{200/255, 0, 1})
            local x,y = battler:getRelativePos(battler.width/2, battler.height/2, Game.battle)
            sprite_s[battler] = createParticle(x-5,y+5)

            battler.chara.perseverance = true
            spell_finished = true
        end

    if anim_finished then
         Game.battle:finishAction()
         Game.battle.timer:after(1.2, function()
         for _, sprit in pairs(sprite_s) do
            sprit:remove()
        end
        end)
    end
    end)


    return false
end


return spell