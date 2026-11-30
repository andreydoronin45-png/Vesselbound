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
    vessel:hurt(math.huge, true, nil, {swoon = true})
    vessel.usedup = true
    cutscene:wait(1.6)

    
    target:statusMessage("msg", "connected", {1,0,0})
    Assets.playSound("break1")
    cutscene:fadeIn(0.01, {music = true})
    soul:remove()
    connection:remove()
    target:removeFX(outline)

    end,

    disconnect = function(cutscene, vessel, target)
        if not target or not target.connected then return end
        cutscene:wait(0.3)
        cutscene:fadeOut(0.01, {music = true})
        cutscene:wait(0.8)
        local tx, ty = vessel:getRelativePos(vessel.width/2, vessel.height/2, Game.battle)
        local soul = Sprite("effects/vessel/soul", tx, ty)
        local connection = Sprite("effects/vessel/spr_rose", tx+32, ty+30)
        connection:setOrigin(0.5, 0.5)
        connection:setScale(2, 2)
        local outline = vessel:addFX(OutlineFX({1, 0, 0, 1}, {thickness = 2, cutout = true}))
        outline.layer = Game.fader.layer + 1
        soul.layer = Game.fader.layer + 2
        connection.layer = Game.fader.layer + 1
        Game.stage:addChild(soul)
        Game.stage:addChild(connection)
        connection:play(1/12, false)
        cutscene:wait(1.2)

        target:onDisconnect()
        vessel.usedup = false
        
        vessel.chara:setHealth(vessel.chara:getStat("health"))
        vessel:checkHealth(false)
        Assets.playSound("break1")
        cutscene:fadeIn(0.01, {music = true})
        soul:remove()
        connection:remove()
        vessel:removeFX(outline)
    end
}