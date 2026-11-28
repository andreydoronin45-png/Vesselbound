return {
    -- The inclusion of the below line tells the language server that the first parameter of the cutscene is `BattleCutscene`.
    -- This allows it to fetch us useful documentation that shows all of the available cutscene functions while writing our cutscenes!

    ---@param cutscene BattleCutscene
    orange_taunt = function(cutscene, battler, enemy)
        -- Open textbox and wait for completion
        cutscene:text("* Orange is taunting\nthe dummy.")
        local x, y = battler:getRelativePos(battler.width/2, battler.height/2, Game.battle)

        -- Hurt the target enemy for 1 damage
        Assets.playSound("damage")
        enemy:hurt(1, battler)

        -- Wait 1 second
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