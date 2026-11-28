return {
    -- The inclusion of the below line tells the language server that the first parameter of the cutscene is `BattleCutscene`.
    -- This allows it to fetch us useful documentation that shows all of the available cutscene functions while writing our cutscenes!

    ---@param cutscene BattleCutscene
   connect = function(cutscene, vessel, target)
    
    --vessel:setAnimation("other/connect")
    cutscene:wait(1)
    vessel:setAnimation("other/connectend")
    cutscene:wait(1.2)
    cutscene:fadeOut(0.01, {music = true})
    -- blacks screen

    cutscene:wait(0.8)
    local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)
    local soul = Sprite("effects/vessel/soul", tx, ty)
    local connection = Sprite("effects/vessel/spr_rose", tx+32, ty + 30)
    connection:setOrigin(0.5,0.5)
    connection:setScale(2,2)
    local outline = target:addFX(OutlineFX({1, 0, 0, 1}, {thickness = 2, cutout = true}))
    outline.layer = Game.fader.layer + 1
    soul.layer = Game.fader.layer + 2
    connection.layer = Game.fader.layer + 1
    Game.stage:addChild(soul)
    cutscene:wait(0.5)

    --show target being connected
    Game.stage:addChild(connection)
    connection:play(1/12, false)
    --use up the vessel
    target:onConnect()
    target.chara.color = {1,0,0}
    target:heal(math.huge, nil, true, false)
    vessel:hurt(math.huge, true, nil, {swoon = true})
    vessel.usedup = true
    cutscene:wait(1.6)

    --fade in
    target:statusMessage("msg", "connected", {1,0,0})
    Assets.playSound("break1")
    cutscene:fadeIn(0.01, {music = true})
    soul:remove()
    connection:remove()
    target:removeFX(outline)

    end
}