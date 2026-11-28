local spell, super = Class(Spell, "double_cut")

function spell:init()
    super.init(self)

    -- Display name
    self.name = "DoubleCut"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.color = {0, 1, 1}
    self.cast_anim = "battle/attack_slow"
    -- Battle description
    self.effect = "Knockout\nDamage"

    -- Menu description
    self.description = "Knock the enemy out cold, Sparing them if they became TIRED. Damage depends on both battlers Attack"

    -- TP cost
    self.cost = 32

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "enemy"

    -- Tags that apply to this spell
    self.tags = { "electric", "damage" }
    self.select_anim = "battle/actready"
    self.cast_anim = "battle/act"
end


function spell:getCastMessage()
    return "* Aqua & Orange cast "..self:getCastName().."!"
end


function spell:onCast(user, target)
    local actor = Game.battle:getPartyBattler("aqua")
    local target_damage = (user.chara:getStat("attack") * 4)
    local actor_damage = (user.chara:getStat("attack") * 6)
    local final_damage = math.ceil((actor_damage + target_damage) - (target.defense * 3) / 2) --damage occurs twice
    Game.battle.timer:script(function(wait)
    user:setAnimation("battle/attack_ready")

    local ax,ay = actor:getPosition(user.width/2, user.height/2, Game.battle)
    local x, y = user:getPosition(user.width/2, user.height/2, Game.battle)
    local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)

    actor:setAnimation("team/punch_b")
    user:slideTo(tx - target.width * 1.5 , ty + target.height/2 , 0.9, "in-out-sine")
    actor:slideTo(tx - target.width * 1.5 , ty + target.height/2 , 0.95, "in-quad")
    user.layer = user.layer + 1
    actor.layer = actor.layer + 1
    wait(0.90)
    user:setAnimation("battle/attack_slow")
    wait(0.2)
    actor:setAnimation("team/punch_c")
    wait(0.1)
    
    if target.tired == true then
        Assets.playSound("saber3")
        wait(0.15)
        target:statusMessage("msg", "knockout", {255/255, 155/255, 75/255})
        target:hurt(math.ceil(final_damage/8), user) -- deal less damage if already tired
        Assets.playSound("snd_orange_knockout")
        wait(0.15)
        target:spare(true)
    else
        Assets.playSound("snd_anime_punch") -- perfect punch!
        wait(0.15)
        target:hurt(final_damage/2, user)
        target:hurt(final_damage/2, actor)
        if target.tired == true then  --check again after damage
            target:move(0,-30, 1)
            target:statusMessage("msg", "knockout", {255/255, 155/255, 75/255})
            Assets.playSound("snd_orange_knockout")
            wait(0.3)
            target:spare(true)

            end

         end
    
    wait(0.25)
    actor:slideTo(ax, ay, 0.6, "in-out-sine")
    actor:setAnimation("team/punch_b")
    user:slideTo(x, y, 0.6, "in-out-sine")
    wait(0.3)
    actor:setAnimation("battle/victory")

    user.layer = user.layer - 1
    actor.layer = actor.layer - 1

    Game.battle:finishAction()
        end)
    return false
end


return spell
