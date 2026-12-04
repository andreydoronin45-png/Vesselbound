return {
    intro = function(cutscene)
        local ralsei = cutscene:getCharacter("ralsei")
        if not ralsei then return end

        local player_name = Game.save_name or "Vessel"

        ralsei:setFacing("up")
        cutscene:wait(1.0)

        cutscene:walkTo(ralsei, ralsei.x, ralsei.y - 45, 1.8, "up")
        cutscene:wait(2.1)

        cutscene:setSpeaker(ralsei)
        cutscene:text("* The Grand Fountain...[wait:10] is gone.", "down")
        cutscene:text("* Susie and " .. player_name .. " are back in the closet now.", "down_alt")

        cutscene:wait(0.8)

        cutscene:text("* The final tragedy I tried so hard to hide from them...", "frown")
        cutscene:text("* To save the worlds,[wait:5] the dark kingdom had to be banished.", "pleading_closed")
        cutscene:text("* I knew that from the very start.[wait:10] I made my peace with it.", "down_alt")

        cutscene:wait(0.7)

        cutscene:text("* A Darkner isn't real.[wait:10] I wasn't supposed to remain once the dark faded.", "down")
        cutscene:text("* ...Then why am I still standing here?", "frown")
        cutscene:text("* Why am I still breathing in front of this blinding wall?", "pleading_closed")

        cutscene:wait(0.6)

        cutscene:text("* Castle Town has gone completely silent.", "down")
        cutscene:text("* Just like it was in the beginning...[wait:10] before anyone ever fell down here.", "down_alt")
        cutscene:text("* ...I have to go down there and see what's left of my kingdom.", "frown")
    end
}
