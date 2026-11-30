return {
    
    

    
    orange_taunt = function(cutscene, battler, enemy)
        
        cutscene:text("* Orange is taunting\nthe dummy.")
        local x, y = battler:getRelativePos(battler.width/2, battler.height/2, Game.battle)

        
        Assets.playSound("damage")
        enemy:hurt(1, battler)

        
        cutscene:wait(1)
        local orange_guy = cutscene:getCharacter("orange")
        orange_guy:setAnimation("battle/intro")
         cutscene:text("* [color:orange]Come on Chibi! is this all you got?[color:reset]", "orange_default", "orange")
         enemy:alert()
         cutscene:wait(1)
         cutscene:text("The dummy accepts the challenge.\nAttack increased!")
         enemy.attack = enemy.attack + 3

        if cutscene:getCharacter("seth") then
            local purple = cutscene:getCharacter("seth")
            purple:setAnimation("panic")
            cutscene:text("* [color:purple]Don't taunt them![color:reset]", "seth_default", "seth")
        end
         enemy:addMercy(25)
    end
}