return {
    intro = function(cutscene)
        local ralsei = cutscene:getCharacter("ralsei")
        if not ralsei then return end

        local player_name = Game.save_name or "Vessel"

        ralsei:setFacing("up")
        cutscene:wait(0.8)

        cutscene:walkTo(ralsei, "ralsei", 1.8, "up")
        cutscene:wait(2.1)

        ralsei:setFacing("up")

        cutscene:setSpeaker(ralsei)
        cutscene:text("* The Grand Fountain...\n[wait:10]It's really gone.", "down")
        cutscene:text("* Susie and " .. player_name .. " made it back to the closet.", "down_alt")

        cutscene:wait(0.6)

        cutscene:text("* The final tragedy\nI tried so hard\nto hide from them...", "frown")
        cutscene:text("* To save the worlds,\nthe dark kingdom\nhad to be banished.", "pleading_closed")
        cutscene:text("* I knew that from\nthe very start.", "down_alt")
        cutscene:text("* I made my peace with it.", "down_alt")

        cutscene:wait(0.7)

        cutscene:text("* ...But Kris...", "frown")
        cutscene:text("* Their body was being\nheld together by\nthe darkness alone.", "pleading_closed")
        cutscene:text("* I knew that...\n[wait:8]and I still told you\nto seal every Fountain.", "down_alt")
        cutscene:text("* If Kris is gone...\n[wait:10]then that's on me.", "down")

        cutscene:wait(0.7)

        cutscene:text("* A Darkner isn't real.", "down")
        cutscene:text("* I wasn't supposed\nto remain once\nthe dark faded.", "down")
        cutscene:text("* ...Then why am I\nstill standing here?", "frown")
        cutscene:text("* Why am I still\nbreathing before this blinding wall?", "pleading_closed")

        cutscene:wait(0.8)

        cutscene:text("* Castle Town has gone\ncompletely silent.", "down")
        cutscene:text("* Just like it was in the beginning...", "down_alt")
        cutscene:text("* ...before anyone ever fell down here.", "down_alt")
        cutscene:text("* ...I have to go down and see what's left.", "frown")
    end
}
