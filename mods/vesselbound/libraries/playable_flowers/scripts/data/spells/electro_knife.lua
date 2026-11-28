local spell, super = Class(Spell, "electro_knife")

function spell:init()
    super.init(self)

    -- Display name
    self.name = "ElectroKnife"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.color = {0, 1, 1}

    -- Battle description
    self.effect = "Electric\nDamage"

    -- Menu description
    self.description = "throw an electric induced knife, impaling enemy. the knife deals damage each turn or if the victim was attacked"

    -- TP cost
    self.cost = 40

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "enemy"

    -- Tags that apply to this spell
    self.tags = { "electric", "damage" }
    self.select_anim = "battle/actready"
    self.cast_anim = "battle/act"
end


function spell:getCastMessage()
    return "* Aqua & Seth cast "..self:getCastName().."!"
end


function spell:onCast(user, target)
    local actor = Game.battle:getPartyBattler("aqua")
    local target_damage = (user.chara:getStat("magic") * 5)
    local actor_damage = (user.chara:getStat("attack") * 5)
    local final_damage = (actor_damage + target_damage) - (target.defense * 3)
    actor:setAnimation("team/nerd")

    Game.battle.timer:script(function(wait)
            wait(3.5)
            actor:setAnimation("battle/idle")
    end)
    
    local x, y = actor:getRelativePos(user.width, user.height/2 + math.random(0,-30), Game.battle)
    local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)
    local knife = electro_knife_object(false, user, target, actor, x, y, tx, ty, final_damage, function(pressed)
        Game.battle.timer:after(0.5, function ()
            Game.battle:finishActionBy(user)
        end)
    end)
    Game.battle:addChild(knife)

    return false
end


return spell
