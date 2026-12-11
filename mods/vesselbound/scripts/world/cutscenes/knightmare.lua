local function violentRoute()
    -- The engine persists violent encounter completions in save flags.
    -- The opening Kris encounter is mandatory and does not define a route.
    for key, value in pairs(Game.flags or {}) do
        if value == true and type(key) == "string" and key:match("^encounter#.+:violenced$")
            and key ~= "encounter#kris:violenced" and key ~= "encounter#roaring_knight_kris:violenced" then
            return true
        end
    end
    return false
end

local function additive(sprite)
    function sprite:draw()
        local mode, alpha = love.graphics.getBlendMode()
        love.graphics.setBlendMode("add", "alphamultiply")
        Sprite.draw(self)
        love.graphics.setBlendMode(mode, alpha)
    end
end

-- Same textures, colors and timings as Fire Swing's orange teleport.
local function teleport(world, x, y, appear)
    local function effect(path, sx, sy, color, layer)
        local sprite = Sprite(path, x, y)
        sprite:setOrigin(0.5, 0.5)
        sprite:setScale(sx, sy)
        sprite.color, sprite.alpha = color, 0
        additive(sprite)
        world:spawnObject(sprite, layer)
        return sprite
    end
    local vortex = effect("effects/explosion_vfx_vortex", appear and 0.65 or 0.20,
        appear and 0.65 or 0.20, {1, 0.38, 0.08}, WORLD_LAYERS.above_events + 1)
    vortex.rotation = math.rad(math.random(0, 360))
    local mid, last = appear and 0.40 or 0.50, appear and 0.10 or 0.75
    world.timer:tween(0.08, vortex, {scale_x=mid, scale_y=mid, rotation=vortex.rotation+math.rad(60), alpha=0.75}, "out-quad", function()
        if not vortex.parent then return end
        world.timer:tween(0.18, vortex, {scale_x=last, scale_y=last, rotation=vortex.rotation+math.rad(120), alpha=0}, "in-cubic", function()
            if vortex.parent then vortex:remove() end
        end)
    end)
    local flash = effect("effects/explosion_vfx_shine", 0.1, 0.6, {1, 0.55, 0.16}, WORLD_LAYERS.above_events + 2)
    world.timer:tween(0.07, flash, {scale_x=0.45, scale_y=1.1, alpha=0.9}, "out-quad", function()
        if not flash.parent then return end
        world.timer:tween(0.16, flash, {scale_x=0.9, scale_y=0.15, alpha=0}, "in-quad", function()
            if flash.parent then flash:remove() end
        end)
    end)
end

local function addAura(sprite)
    local shader = love.graphics.newShader([[
        extern vec3 glow_color;
        extern number alpha_mul;
        vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen_coords) {
            vec4 pixel = Texel(tex, uv) * color;
            if (pixel.a <= 0.01) return vec4(0.0);
            return vec4(glow_color, pixel.a * alpha_mul);
        }
    ]])
    shader:send("glow_color", {1, 0.4549, 0.1373})
    function sprite:draw()
        local previous = love.graphics.getShader()
        local mode, alpha = love.graphics.getBlendMode()
        local t = love.timer.getTime()
        local pulse = 0.88 + 0.12 * math.sin(t * 5)
        love.graphics.setBlendMode("add", "alphamultiply")
        love.graphics.setShader(shader)
        for _, ring in ipairs({{2.8+math.sin(t*3.5)*0.6, 0.26}, {1.3, 0.58}}) do
            shader:send("alpha_mul", ring[2]*pulse)
            for i = 0, 7 do
                local angle = i*math.pi/4
                love.graphics.push()
                love.graphics.translate(math.cos(angle)*ring[1], math.sin(angle)*ring[1])
                Sprite.draw(self)
                love.graphics.pop()
            end
        end
        love.graphics.setShader(previous)
        love.graphics.setBlendMode(mode, alpha)
        Sprite.draw(self)
    end
end

return {
    prebattle = function(cutscene)
        local world = cutscene.world
        local player = world.player
        local temporary = {}
        local function character(id, x, y)
            local chara = cutscene:getCharacter(id)
            if not chara then
                chara = cutscene:spawnNPC(id, x, y, {facing="up", solid=false, talk=false})
                temporary[#temporary+1] = chara
            end
            return chara
        end
        local susie = character("susie", 288, 510)
        local ralsei = character("ralsei", 390, 510)
        local knight_actor = Registry.createActor("knightmare_scene")
        local susie_portrait_actor = Registry.createActor("susie")
        local ralsei_portrait_actor = Registry.createActor("ralsei")
        -- Use verified alternatives when a player has selected alternate actor styles.
        local susie_fallback = {angry="teeth_angry", intense_angry="teeth_angry_b", shock_nervous="shock", surprise_frown="shock", angry_unsure="nervous_annoyed", teeth_b="teeth", angry_b="teeth_angry", unsure="nervous", concerned="nervous", neutral_side="neutral", sincere="smile", sad_frown="down"}
        local ralsei_fallback = {concern="sad", scared="surprise", pleading="sad", disappointed_down="look_down", small_smile="sad_smile"}
        local function speak(chara, portrait, text, top, style)
            cutscene:setSpeaker(chara, false)
            local actor = chara.actor or chara
            if chara == susie then
                actor = susie_portrait_actor
                actor.portrait_path = "face/susie"
                if portrait and portrait:sub(1, 6) == "bangs/" then
                    actor.portrait_path = "face/susie_bangs"
                    portrait = portrait:sub(7)
                end
            elseif chara == ralsei then
                actor = ralsei_portrait_actor
                actor.portrait_path = "face/ralsei"
            end
            if portrait and not Assets.getTexture(actor:getPortraitPath() .. "/" .. portrait) then
                local fallback = chara == susie and susie_fallback or ralsei_fallback
                portrait = fallback[portrait] or "neutral"
            end
            local line = "* " .. text
            if style == "knightmare" then
                line = "[color:#FF8000][shake:1]" .. line .. "[shake:0][color:reset]"
            end
            cutscene:text(line, portrait, actor, {top=top, talk=false})
        end
        local opening_dialogue = true
        local function k(face, text)
            speak(knight_actor, face, text, false, "knightmare")
        end
        local function s(face, text)
            speak(susie, face, text, opening_dialogue)
        end
        local function r(face, text)
            speak(ralsei, face, text, false)
        end
        player:cancelFollowerTweens()
        cutscene:detachFollowers()
        for _, follower in ipairs(world.followers) do
            follower.returning = false
        end
        -- Resolve the normal spawn camera before moving anyone offscreen.
        local camera_bounds = world.camera.keep_in_bounds
        local spawn_camera_x, spawn_camera_y = world.camera:getTargetPosition()
        cutscene:detachCamera()
        world.camera:setPosition(spawn_camera_x, spawn_camera_y)
        world.camera:keepInBounds()
        local _, camera_y = world.camera:getPosition()
        local half_height = world.camera.height / world.camera.zoom_y / 2
        local bottom = camera_y + half_height
        local opening_knight_y = math.min(-10, camera_y - half_height - 76)
        player:setPosition(285, bottom + 70)
        player:setFacing("up")
        susie:setPosition(340, bottom + 55)
        susie:setFacing("up")
        ralsei:setPosition(395, bottom + 80)
        ralsei:setFacing("up")

        local knight = Sprite("cutscene/knightmare/back", 340, opening_knight_y)
        knight:setOrigin(0.5, 0.5)
        knight:setScale(2)
        knight:setAnimation({"cutscene/knightmare/back", 1/6, true})
        addAura(knight)
        local float_base_y = opening_knight_y
        local float_time = 0
        local sprite_update = knight.update
        function knight:update()
            sprite_update(self)
            float_time = float_time + DT
            self.y = float_base_y + math.sin(float_time * 2.4) * 3
        end
        world:spawnObject(knight, WORLD_LAYERS.above_events)
        -- Match the four-frame walk cycles to each character's entrance speed.
        -- Only accelerate the entrance cadence; do not alter movement or global actor timing.
        local entrance_time = 1.1
        local function entranceWalk(chara, x, y)
            local sprite = chara.sprite
            local original_update = sprite.update
            local own_update = rawget(sprite, "update")
            local distance = math.max(math.abs(x - chara.x), math.abs(y - chara.y))
            -- Kristal's normal walk cadence is one frame per 30 world pixels,
            -- with a minimum of four frames/sec. Use a brisker 20px stride here.
            local frame_rate = math.max(6, distance / entrance_time / 20)
            sprite.walk_frame = 2
            sprite.update = function(self)
                if self.walking then
                    self.walk_speed = frame_rate
                end
                original_update(self)
            end
            local finished = cutscene:walkTo(chara, x, y, entrance_time, "up")
            return finished, function()
                sprite.update = own_update
                sprite.walking = false
                sprite.walk_frame = 1
                sprite:setFrame(1)
            end
        end
        local entered_player, restore_player = entranceWalk(player, 285, 515)
        local entered_susie, restore_susie = entranceWalk(susie, 340, 430)
        local entered_ralsei, restore_ralsei = entranceWalk(ralsei, 395, 510)
        cutscene:wait(function() return entered_player() and entered_susie() and entered_ralsei() end)
        restore_player()
        restore_susie()
        restore_ralsei()
        susie:setAnimation({"point_up", 1/6, true})
        s("angry", "HEY, YOU!!")
        s("intense_angry", "WHAT THE HELL DID YOU DO TO—")
        susie:setSprite("shock_up")
        s("concerned", "…[wait:0.65s] K-Kris?")
        -- Keep the shocked pose throughout the upward pan and monologue.
        opening_dialogue = false
        world.camera.keep_in_bounds = false
        cutscene:wait(cutscene:panTo(340, opening_knight_y, 1.15, "in-out-quad"))
        k(nil, "Susie…")
        k(nil, "Oh, Susie…")
        knight:setAnimation({"cutscene/knightmare/turn", 0.13, false})
        cutscene:wait(0.26)
        knight:setAnimation({"cutscene/knightmare/turned", 1/6, true})
        cutscene:wait(0.5)
        k("happy", "You didn’t recognize your best friend?")
        k("disappointed", "Haha…[wait:0.65s] That hurts.")
        k("neutral", "…")
        k("neutral", "I was wondering when you two would show up.")
        k("neutral", "And yet…")
        k("disgusted", "You brought that thing with you?")
        cutscene:wait(0.5)
        k("happy", "Haha…[wait:0.65s] Didn’t take you long to find another body, did it?")
        if violentRoute() then
            k("happy", "I hear you’ve been having quite a bit of fun without me.")
            k("disappointed", "You don’t really care what happens to anyone here, do you?")
            k("happy", "Haha…[wait:0.65s] At least you’re not wearing my face anymore.")
        else
            k("happy", "I see you’ve been getting along with everyone, too.")
            k("neutral", "Maybe I was the problem all along.")
        end
        k("neutral", "…")
        k("disgusted", "You know,[wait:0.4s] I used to hate putting you back.")
        k("neutral", "But what choice did I have?")
        k("disgusted", "I could barely stand without you.")
        k("neutral", "And with you…")
        k("disappointed", "Well,[wait:0.55s] everyone seemed to like me a little more.")
        k("happy", "Isn’t that funny?")
        k("neutral", "…")
        k("disappointed", "I thought you guys would come looking for me.")
        k("disgusted", "Instead,[wait:0.4s] here you are, helping it.")
        k("neutral", "…")
        k("disappointed", "That’s a little disappointing.")
        cutscene:wait(0.5)
        k("neutral", "But back to You…")
        k("neutral", "You’ve seen the prophecy, haven’t you?")
        k("disappointed", "That last part…")
        k("disgusted", "Does it bother you at all?")
        k("happy", "Or are you just looking forward to seeing it happen?")
        k("neutral", "Haha…")
        k("happy", "Actually,[wait:0.55s] I think I’m beginning to understand you.")
        knight:setAnimation({"cutscene/knightmare/raise", 0.13, false})
        cutscene:wait(0.39)
        knight:setSprite("cutscene/knightmare/raise_3")
        cutscene:wait(0.6)
        teleport(world, knight.x, knight.y, false)
        world.timer:tween(0.30, knight, {scale_y=0.16}, "in-quad")
        cutscene:wait(0.30)
        knight.visible = false
        cutscene:wait(cutscene:fadeOut(0.3, {music=false}))
        world.camera:setPosition(340, 350)
        player:setPosition(285, 425)
        susie:setPosition(340, 390)
        susie:resetSprite()
        susie:setFacing("up")
        ralsei:setPosition(395, 425)
        float_base_y = 190
        knight:setPosition(340, float_base_y + math.sin(float_time * 2.4) * 3)
        knight:setScale(2)
        knight:setAnimation({"enemies/knight_kris/overworld_idle", 1/6, true})
        -- Reverse the departure squash while the blackout lifts.
        knight.scale_y = 0.16
        knight.visible = true
        local fade_done = cutscene:fadeIn(0.4, {music=false})
        cutscene:wait(0.08)
        teleport(world, knight.x, knight.y, true)
        world.timer:tween(0.30, knight, {scale_y=2}, "out-quad")
        cutscene:wait(fade_done)
        cutscene:wait(0.15)
        s("angry_c", "Kris!?")
        s("angry_unsure", "What the hell happened to you!?")
        s("angry_down", "And KING!?")
        s("angry_unsure", "Did you seriously just…!?")
        k("neutral", "He wouldn’t let me through.")
        s("angry_b", "THAT’S IT!?")
        s("angry_c", "THAT’S YOUR DAMN EXCUSE!?")
        s("angry", "And what the hell were you even talking about!?")
        k("neutral", "Oh?")
        k("happy", "It hasn’t told you anything?")
        s("unsure", "…[wait:0.65s] What?")
        k("happy", "Haha…[wait:0.65s] Never mind.")
        k("disappointed", "It’s not like you’d believe me anyway.")
        r("unsure", "Kris…")
        r("scared", "You’re not planning on hurting them, are you?")
        r("terrified_up", "You know how important they are to the prophecy…")
        k("disappointed", "Oh,[wait:0.4s] Ralsei…")
        k("happy", "What would you ever do without it?")
        r("disappointed_down", "…")
        r("down", "Kris,[wait:0.55s] you’re important to me, too.")
        r("disappointed_down", "I still want you to be there at the end.")
        k("neutral", "…")
        s("concerned", "Look,[wait:0.4s] Kris.")
        s("bangs/neutral", "Whatever happened between you two…")
        s("annoyed_down_alt", "They’re my friend, too,[wait:0.4s] alright?")
        s("angry_unsure", "I’m not gonna let you hurt them.")
        k("disappointed", "Your friend, too?")
        k("neutral", "Haha…[wait:0.65s] I see.")
        k("happy", "First Ralsei, and now Susie…")
        k("happy", "You’ve done quite well for yourself.")
        s("annoyed_down_alt", "…[wait:0.65s] Kris.")
        s("bangs/neutral", "You’re not seriously gonna fight us over this.")
        k("neutral", "Why not?")
        k("disappointed", "We’ve fought for less.")
        -- Move away from Knightmare while still facing them. Tween the
        -- coordinates directly so collision/follower movement cannot eat the step.
        cutscene:wait(0.25)
        susie:setFacing("up")
        susie:setAnimation({"walk_bangs_unhappy/up", 0.25, true})
        local retreat_x, retreat_y = susie.x, susie.y + 24
        local retreat_done = false
        world.timer:tween(0.5, susie, {x=retreat_x, y=retreat_y}, "linear", function()
            retreat_done = true
        end)
        cutscene:wait(function() return retreat_done end)
        susie:setPosition(retreat_x, retreat_y)
        susie:setSprite("walk_bangs_unhappy/up_1")
        cutscene:wait(0.5)
        k("happy", "Haha…[wait:0.65s] There it is.")
        k("neutral", "…")
        k("red_eye", "I wonder[wait:0.65s] if you’ll still get up after this one.")
        local knight_screen_x, knight_screen_y = knight:getScreenPos()
        knight:remove()
        for _, chara in ipairs(temporary) do chara:remove() end
        -- Keep the final shot and party formation during the battle transition.
        cutscene:after(function()
            if Game.world == world and not Game.battle and world.map.id == "grand_fountain" then
                Game:encounter("roaring_knight_kris", true)
                local battle = Game.battle
                -- The battle has captured the party transition; clear the temporary retreat pose.
                susie:resetSprite()
                -- Use the cutscene's final on-screen position as the enemy's
                -- transition origin, without registering a persistent world enemy.
                for _, enemy in ipairs(battle.enemies) do
                    if enemy.id == "roaring_knight_kris" then
                        local sprite = enemy.sprite
                        local offset_x, offset_y = 0, 0
                        if sprite and sprite.texture then
                            sprite.y = enemy.float_base_y + math.sin(float_time * 2.4) * 3
                            enemy.float_time = float_time
                            local ox, oy = sprite:getRelativePos(sprite.texture:getWidth()/2, sprite.texture:getHeight()/2, battle)
                            offset_x, offset_y = ox - enemy.x, oy - enemy.y
                        end
                        local x, y = knight_screen_x - offset_x, knight_screen_y - offset_y
                        battle.enemy_beginning_positions[enemy] = {x, y}
                        enemy:setPosition(x, y)
                        break
                    end
                end
                world.timer:script(function(wait)
                    while Game.battle == battle and Game.world == world do
                        wait()
                    end
                    if Game.world ~= world or world.map.id ~= "grand_fountain" or Game.battle then return end
                    susie:resetSprite()
                    world:attachFollowers()
                    local camera = world.camera
                    -- Calculate the normal bounded target without snapping the shot.
                    camera.keep_in_bounds = camera_bounds
                    local x, y = camera:getTargetPosition()
                    camera.keep_in_bounds = false
                    camera:panTo(x, y, 0.6, "in-out-quad", function()
                        if Game.world == world and world.map.id == "grand_fountain" and not Game.battle then
                            camera.keep_in_bounds = camera_bounds
                            world:setCameraAttached(true)
                        end
                    end)
                end)
            else
                world.camera.keep_in_bounds = camera_bounds
                world:setCameraAttached(true)
                susie:resetSprite()
                world:attachFollowers()
            end
        end)
    end
}
