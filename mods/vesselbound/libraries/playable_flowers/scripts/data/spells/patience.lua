local spell, super = Class(Spell, "patience")

function spell:init()
    super.init(self)
    -- Display name
    self.name = "Patience"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.cast_anim = "battle/team"

    self.effect = "Patience\nSoul"
    self.color = {0,1,1}
    -- Menu description
    self.description = "channel your PATIENCE SOUL into the Battlefield.\nPressing [bind:cancel] creates an aura slowing bullets"

    -- TP cost
    self.cost = 75

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "none"

    -- Tags that apply to this spell
    self.tags = {"buff"}
end


function spell:getCastMessage(user, target)
    return "* "..user.chara:getName().." Channels her "..self:getCastName().." SOUL!\npress [bind:cancel] to slow nearby bullets!"
end



function spell:onCast(user, target)
    Game.battle:set_aqua_soul(3)

    Game.battle.timer:script(function(wait)
        user:flash(nil,nil,nil,nil,{0, 1, 1})
        wait(0.2)
        user:setAnimation("battle/spell_ult_a")
          -- show soul
          wait(1)
        local x, y = user:getPosition(user.width, user.height/2, Game.battle)
        local soul = Sprite("effects/aqua/soul_outline", x+10,y-115)
        soul:setOrigin(0.5,0.5)
        soul:setScale(1,1)
        Game.stage:addChild(soul)

        local scalesoul = AfterImage(soul, 2, 0.1)
        local scalesoul2 = AfterImage(soul, 3, 0.1)

        soul.layer = Game.fader.layer + 1
        scalesoul.layer = Game.fader.layer + 1
        scalesoul2.layer = Game.fader.layer + 1

        Game.stage:addChild(scalesoul)
        Game.stage:addChild(scalesoul2)
        Assets.playSound("snd_great_shine")
        Game.battle.timer:tween(2, scalesoul, {scale_x=6, scale_y=6}, "out-quad", function()
        end)
        Game.battle.timer:tween(3, scalesoul2, {scale_x=3, scale_y=3}, "out-quad", function()
        end)
        wait(2)
        soul:slideTo(soul.x, soul.y -200, 1.4, "in-out-sine")
        wait(1)
        user:flash()
        wait(0.2)
        user:setAnimation("battle/spell_ult_c")
        wait(1)
        soul:remove()
        Game.battle:finishAction()

    end)
    return false

end

return spell