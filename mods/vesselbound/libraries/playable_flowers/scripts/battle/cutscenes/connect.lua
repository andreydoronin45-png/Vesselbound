return {
    
    

    
   connect = function(cutscene, vessel, target)
    
    
    cutscene:wait(1)
    vessel:setAnimation("other/connectend")
    cutscene:wait(1.2)
    cutscene:fadeOut(0.01, {music = true})
    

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

    
    Game.stage:addChild(connection)
    connection:play(1/12, false)
    
    target:onConnect()
    target.chara.color = {1,0,0}
    target:heal(math.huge, nil, true, false)
    if target.sleeping then target:setSleeping(false) end
    local merciless = Game.battle.encounter.merciless
    if merciless then
        vessel.usedup = true
        vessel.chara:setHealth(-999)
        vessel:swoon()
    else
        vessel:hurt(math.huge, true, nil, {swoon = true})
        vessel.usedup = true
    end
    cutscene:wait(1.6)

    
    target:statusMessage("msg", "connected", {1,0,0})
    Assets.playSound("break1")
    cutscene:fadeIn(0.01, {music = true})
    soul:remove()
    connection:remove()
    target:removeFX(outline)

    end
}
