local spell, super = Class(Spell, "knockout")

function spell:init()
    super.init(self)

    -- Display name
    self.name = "Knockout"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.cast_anim = nil

    -- Battle description
    self.effect = "Knockout\ndamage"
    -- Menu description
    self.description = "Knock the enemy out cold, Sparing them if they became TIRED. Damage depends on Attack"

    -- TP cost
    self.cost = 32

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "enemy"

    -- Tags that apply to this spell
    self.tags = {"spare_tired", "damage"}
end


--todo: animation, hitsound then knockout.
function spell:onCast(user, target)
    local _, yellowhat_count = user.chara:checkArmor("yellowhat")
    local magic_part = user.chara:getStat("magic") * 3
    local attack_part = user.chara:getStat("attack") * 6
    local damage = math.ceil((magic_part + attack_part) - (target.defense * 3))

    local x, y = user:getPosition(user.width/2, user.height/2, Game.battle)
    local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)

    Game.battle.timer:script(function(wait)
    user:setAnimation("battle/attack_ready")

    
    user:slideTo(tx - target.width * 1.5 , ty + target.height/2 , 0.75, "in-out-sine")
    user.layer = user.layer + 1
    wait(0.80)
    user:setAnimation("battle/attack_slow")
    wait(0.2)
    
    if target.tired == true then
        Assets.playSound("saber3")
        wait(0.15)
        target:statusMessage("msg", "knockout", {255/255, 155/255, 75/255})
        target:hurt(math.ceil(damage/8), user) -- deal less damage if already tired
        Assets.playSound("snd_orange_knockout")
        wait(0.15)
        target:spare(true)
    else
        Assets.playSound("snd_anime_punch") -- perfect punch!
        wait(0.15)
        target:hurt(damage, user)
        if target.tired == true then  --check again after damage
            target:move(0,-30, 1)
            target:statusMessage("msg", "knockout", {255/255, 155/255, 75/255})
            Assets.playSound("snd_orange_knockout")
            wait(0.3)
            target:spare(true)

            end

         end
    
    wait(0.25)
    user:slideTo(x, y, 0.6, "in-out-sine")
    wait(0.3)
    Game.battle:finishAction()
        end)
    return false
end

return spell