---@param cutscene WorldCutscene
return function(cutscene)
    cutscene.world.music:play("THE_HOLY", 0.8, 0.9)

    local player = cutscene.world.player
    player.layer = player.layer + 1 -- this is needed; FountainFloor forces character below it!!!!
    player:setPosition(320, 560)

    cutscene:wait(cutscene:walkTo(player, 320, 320, 6))

    local text

    -- idk if this i accurate but whatever
    -- scr_textsetup(scr_84_get_font("mainbig"), 16777215, x, y, 33, 0, 2, 148, 16, 36, 1);
    -- args: myfont, mycolor, writingx, writingy, charline, shake, rate, textsound, hspace, vspace, special
    local function narratorText(string)
        text = DialogueText("[noskip][style:dark][speed:0.5][voice:none]" .. string, 80, 80)
        text.layer = WORLD_LAYERS["top"]
        text:setParallax(0, 0)
        cutscene.world:addChild(text)

        cutscene:wait(function()
            return not text:isTyping()
        end)

        cutscene:wait(1)
        text:remove()
    end

    --[[
    global.msg[0] = scr_84_get_lang_string("obj_fountainkris_slash_Step_0_gml_112_0"); // (As you stood in front&of the fountain,)/
    global.msg[1] = scr_84_get_lang_string("obj_fountainkris_slash_Step_0_gml_113_0"); // (You felt something strange.)/
    global.msg[2] = scr_84_get_lang_string("obj_fountainkris_slash_Step_0_gml_114_0"); // (It was as if)/
    global.msg[3] = scr_84_get_lang_string("obj_fountainkris_slash_Step_0_gml_115_0"); // (Your very SOUL was glowing...)/%
    instance_create(80 + JA_XOFF, 80, obj_writer);
    ]]

    narratorText("(As you stood in front\nof the fountain,)")
    narratorText("(You felt something strange.)")
    narratorText("(It was as if)")
    narratorText("(Your very SOUL was glowing...)")

    cutscene.world.music:stop()

    local x, y = player:getRelativePos(player.actor:getSoulOffset())

    -- instance_create(x + (sprite_width / 2), y + (sprite_width / 2) + 20, obj_darkfountain_event);
    cutscene.world:addChild(DarkFountainEvent(x, y, function()
        --cutscene.world:loadMap("room2")
        cutscene:endCutscene()
    end))

    cutscene:wait(99)
end