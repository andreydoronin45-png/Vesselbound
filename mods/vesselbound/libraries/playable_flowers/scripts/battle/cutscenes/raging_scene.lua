return {
    raging_orange = function(cutscene, user, target, damage)
         
         local x, y = user:getPosition(user.width, user.height/2, Game.battle)
         local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)
         local start_x, start_y = user.x, user.y
         cutscene:wait(0.1)
         user:slideTo(tx - target.width, ty + target.height/2, 0.75, "in-out-sine")
         user:setAnimation("battle/spell_ult_b")
         cutscene:wait(0.75)
         target:setAnimation("hurt")
         cutscene:fadeOut(0.5, {music = true})
         cutscene:wait(0.7)

         -- show soul
        local x, y = user:getPosition(user.width, user.height/2, Game.battle)
        local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)
        local soul = Sprite("effects/orange/soul", x,y)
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
        cutscene:wait(1.5)

        -- damage time
        local impact_sprites = {}
        for i = 1,14 do
            local ix,iy =  tx + math.random(-1.8*target.width, 1.8*target.width), ty+ math.random(-1.8 *target.height, 1.8*target.height)
            local impact_sprite = Sprite("effects/attack/punch", ix, iy)
            impact_sprite:setOrigin(0.5, 0.5)
            impact_sprite:setScale(2,2)
            impact_sprite:play(1/18, false)
            Game.stage:addChild(impact_sprite)
            impact_sprite.layer = Game.fader.layer + 1
            table.insert(impact_sprites, impact_sprite)
            Assets.playSound("snd_orange_hit")
            cutscene:wait(0.1)
        end
        cutscene:wait(0.1)
        for _, impact_sprite in ipairs(impact_sprites) do
            impact_sprite:remove()
        end

        --- end scene
         user:setAnimation("battle/spell_ult_bend")
         
         if damage * 1.5 >= 900 and damage*5 <1200 then
            damage = 1000 -- a thousand squeaks
         else
            damage = math.min((damage * 1.5), 900) -- not high enough
         end
         

         target:hurt(math.ceil(damage), user, target.onDefeatFatal) --bonus reward for achieving perfect score
         Assets.playSound("snd_anime_punch")

         
         soul:setSprite("effects/orange/soul_outline")

         cutscene:fadeIn(0.01, {music = true})
         cutscene:wait(2)
         soul:remove()
         user:slideTo(start_x, start_y, 0.5, "in-out-sine")
         cutscene:wait(0.5)
         user:setAnimation("battle/idle")
         
         --print(user:getPosition(user.width, user.height/2, Game.battle))

    end
}