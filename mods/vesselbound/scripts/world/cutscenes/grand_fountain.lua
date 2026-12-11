---@param cutscene WorldCutscene
return function(cutscene)
    local world = cutscene.world
    local player = world.player
    local susie = cutscene:getCharacter("susie")
    local ralsei = cutscene:getCharacter("ralsei")

    cutscene:detachFollowers()

    player.layer = player.layer + 1
    player:setPosition(340, 520)

    if susie then
        susie.layer = susie.layer + 1
        susie:setPosition(280, 550)
    end
    if ralsei then
        ralsei.layer = ralsei.layer + 1
        ralsei:setPosition(400, 550)
    end

    local walk_player = cutscene:walkTo(player, 340, 380, 5)
    if susie then
        cutscene:walkTo(susie, 270, 410, 5)
    end
    if ralsei then
        cutscene:walkTo(ralsei, 410, 410, 5)
    end
    cutscene:wait(walk_player)

    cutscene:wait(0.6)
    world.music:stop()

    local x, y = player:getRelativePos(player.actor:getSoulOffset())

    local event = DarkFountainEvent(x, y, function()
        cutscene:attachFollowers()

        local connected_id = Game:getFlag("knight_connected_chara", "none")
        local is_ralsei_route = (connected_id == "ralsei")
            or (#Game.party == 1 and Game.party[1] and Game.party[1].id == "ralsei")

        if is_ralsei_route then
            Game:setPartyMembers("ralsei")
            Game:setFlag("barrier_intro_played", false)
            cutscene:endCutscene()
            world:loadMap("dark/exiled_castletown/fountain", "spawn", "up")
            return
        end

        cutscene:endCutscene()
    end)

    local fountain = world:getEvent("depthfountain") or world.map:getEvent("depthfountain")
    if not event.fountain then
        event.fountain = fountain
    end

    local hazy_tex = Assets.getTexture("effects/explosion_hazy_glow")
    local shine_tex = Assets.getTexture("effects/explosion_vfx_shine")
    local circle_tex = Assets.getTexture("effects/explosion_hazy_circle")
    local wind_tex = Assets.getTexture("effects/explosion_wind")

    event.full_screen_glow = 0
    event.soul_aura_alpha = 0
    event.target_fountain_x = (fountain and fountain.x) or 340
    event.shockwaves = {}
    event.inward_streams = {}
    event.soul_afterimages = {}
    event.afterimage_timer = 0
    event.stream_timer = 0
    event.burst_triggered = false
    event.apex_triggered = false
    event.shake_timer = 0

    local function spawnShockwave(wx, wy, max_scale, speed)
        table.insert(event.shockwaves, {
            x = wx,
            y = wy,
            scale = 0.08,
            max_scale = max_scale or 3.5,
            speed = speed or 0.08,
            alpha = 0.95
        })
    end

    spawnShockwave(x, y, 2.2, 0.06)

    local orig_draw = event.draw
    function event:draw()
        local map_w = (world.map and (world.map.width or 20) * (world.map.tile_width or 40)) or SCREEN_WIDTH
        local map_h = (world.map and (world.map.height or 20) * (world.map.tile_height or 40)) or SCREEN_HEIGHT
        local fill_x, fill_y = -200, -200
        local fill_w, fill_h = map_w + 400, map_h + 400

        if self.t >= 70 and self.t <= 240 then
            self.sprite_x = MathUtils.lerp(self.sprite_x, self.target_fountain_x, 0.035 * DTMULT)
        end

        local sx = self.sprite_x or 340
        local sy = self.sprite_y or 360
        local sr, sg, sb = Game:getSoulColor()

        if self.t >= 240 and not self.apex_triggered then
            self.apex_triggered = true
            spawnShockwave(sx, sy, 3.6, 0.09)
        end

        if self.t >= 400 and not self.burst_triggered then
            self.burst_triggered = true
            spawnShockwave(sx, sy, 6.5, 0.14)
            if world.camera then
                world.camera:shake(5, 5, 0.55)
            end
        end

        if self.t >= 300 and self.t < 400 then
            self.shake_timer = self.shake_timer - DTMULT
            if self.shake_timer <= 0 and world.camera then
                self.shake_timer = 4
                world.camera:shake(1.5, 1.5, 0.12)
            end
        end

        local target_aura = (self.t >= 400) and 1.0 or ((self.t >= 70) and 0.65 or 0.38)
        self.soul_aura_alpha = MathUtils.approach(self.soul_aura_alpha, target_aura, 0.02 * DTMULT)

        local white_mix = MathUtils.clamp((self.t - 300) / 120, 0, 1)
        local lr = MathUtils.lerp(sr, 1.0, white_mix)
        local lg = MathUtils.lerp(sg, 1.0, white_mix)
        local lb = MathUtils.lerp(sb, 1.0, white_mix)

        if self.t < 650 then
            local mode, alpha_mode = love.graphics.getBlendMode()
            love.graphics.setBlendMode("add")

            Draw.setColor(lr, lg, lb, self.soul_aura_alpha * 0.28)
            love.graphics.rectangle("fill", fill_x, fill_y, fill_w, fill_h)

            if hazy_tex then
                local hw, hh = hazy_tex:getWidth(), hazy_tex:getHeight()
                local pulse = 0.94 + 0.06 * math.sin(self.siner * 0.14)
                local big_scale = (5.4 + (self.t >= 300 and 2.5 or 0)) * pulse

                Draw.setColor(lr, lg, lb, self.soul_aura_alpha * 0.55)
                love.graphics.draw(hazy_tex, sx, sy, 0, big_scale, big_scale, hw * 0.5, hh * 0.5)

                Draw.setColor(1, 1, 1, self.soul_aura_alpha * 0.45)
                love.graphics.draw(hazy_tex, sx, sy, 0, big_scale * 0.55, big_scale * 0.55, hw * 0.5, hh * 0.5)
            end

            local ray_count = 12
            local max_len = fill_w + fill_h
            for i = 1, ray_count do
                local base_ang = (i / ray_count) * math.pi * 2 + (self.siner * 0.012)
                local spread = 0.06 + 0.02 * math.sin(self.siner * 0.08 + i)
                local ray_alpha = self.soul_aura_alpha * (0.14 + 0.06 * math.sin(self.siner * 0.1 + i * 1.7))

                Draw.setColor(lr, lg, lb, ray_alpha)
                love.graphics.polygon("fill",
                    sx, sy,
                    sx + math.cos(base_ang - spread) * max_len, sy + math.sin(base_ang - spread) * max_len,
                    sx + math.cos(base_ang + spread) * max_len, sy + math.sin(base_ang + spread) * max_len
                )
            end
            if wind_tex and self.t >= 50 and self.t < 395 then
                self.stream_timer = self.stream_timer - DTMULT
                if self.stream_timer <= 0 then
                    self.stream_timer = (self.t >= 240) and 2 or 4
                    local ang = MathUtils.random(0, math.pi * 2)
                    local dist = MathUtils.random(180, 340)
                    table.insert(self.inward_streams, {
                        ang = ang,
                        dist = dist,
                        max_dist = dist,
                        speed = MathUtils.random(6.5, 11.5),
                        scale = MathUtils.random(0.7, 1.3)
                    })
                end
            end

            if wind_tex then
                local ww, wh = wind_tex:getWidth(), wind_tex:getHeight()
                for i = #self.inward_streams, 1, -1 do
                    local st = self.inward_streams[i]
                    st.dist = st.dist - st.speed * DTMULT
                    if st.dist <= 8 then
                        table.remove(self.inward_streams, i)
                    else
                        local prog = 1 - (st.dist / st.max_dist)
                        local st_alpha = math.sin(prog * math.pi) * 0.85
                        local px = sx + math.cos(st.ang) * st.dist
                        local py = sy + math.sin(st.ang) * st.dist
                        local rot_to_soul = st.ang + math.pi

                        Draw.setColor(lr, lg, lb, st_alpha)
                        love.graphics.draw(wind_tex, px, py, rot_to_soul, st.scale * (1 - prog * 0.5), st.scale * 0.7, ww * 0.5, wh * 0.5)
                    end
                end
            end

            if circle_tex then
                local cw, ch = circle_tex:getWidth(), circle_tex:getHeight()
                for i = #self.shockwaves, 1, -1 do
                    local sw = self.shockwaves[i]
                    sw.scale = sw.scale + sw.speed * DTMULT
                    sw.alpha = sw.alpha - 0.022 * DTMULT
                    if sw.alpha <= 0 or sw.scale >= sw.max_scale then
                        table.remove(self.shockwaves, i)
                    else
                        Draw.setColor(lr, lg, lb, sw.alpha)
                        love.graphics.draw(circle_tex, sw.x, sw.y, 0, sw.scale, sw.scale, cw * 0.5, ch * 0.5)
                    end
                end
            end

            if shine_tex then
                local shw, shh = shine_tex:getWidth(), shine_tex:getHeight()
                local star_pulse = 0.85 + 0.15 * math.sin(self.siner * 0.22)
                local star_scale = (0.75 + self.soul_aura_alpha * 0.85) * star_pulse

                Draw.setColor(1, 1, 1, self.soul_aura_alpha * 0.9)
                love.graphics.draw(shine_tex, sx, sy, 0, star_scale, star_scale, shw * 0.5, shh * 0.5)
                love.graphics.draw(shine_tex, sx, sy, math.pi * 0.5, star_scale * 0.75, star_scale * 0.75, shw * 0.5, shh * 0.5)
            end

            love.graphics.setBlendMode(mode, alpha_mode)
            Draw.setColor(1, 1, 1, 1)

            if self.sprite and self.t >= 240 and self.t < 430 then
                self.afterimage_timer = self.afterimage_timer - DTMULT
                if self.afterimage_timer <= 0 then
                    self.afterimage_timer = (self.t >= 300) and 4.5 or 6.5
                    table.insert(self.soul_afterimages, {
                        x = sx,
                        y = sy,
                        scale = 1.2,
                        alpha = 0.95,
                        grow = (self.t >= 300) and 0.24 or 0.16
                    })
                end
            end

            if self.sprite then
                local sp_w, sp_h = self.sprite:getWidth(), self.sprite:getHeight()
                for i = #self.soul_afterimages, 1, -1 do
                    local ai = self.soul_afterimages[i]
                    ai.alpha = ai.alpha - 0.022 * DTMULT
                    ai.scale = ai.scale + ai.grow * DTMULT
                    if ai.alpha <= 0 then
                        table.remove(self.soul_afterimages, i)
                    else
                        Draw.setColor(sr, sg, sb, ai.alpha)
                        Draw.draw(self.sprite, ai.x, ai.y, 0, ai.scale, ai.scale, sp_w * 0.5, sp_h * 0.5)
                    end
                end
                Draw.setColor(1, 1, 1, 1)
            end
        end

        orig_draw(self)

        if self.t >= 400 and self.rs > 0 then
            local cx = self.target_fountain_x
            for i = 1, 12 do
                Draw.setColor(COLORS.white, (self.rs / 16) - (i / 12))
                local half_w = (i * i) + (self.rs * i)
                love.graphics.rectangle("fill", cx - half_w, 0, half_w * 2, fill_h)
            end
        end

        if self.t >= 400 and self.t < 650 then
            self.full_screen_glow = MathUtils.clamp(self.full_screen_glow + 0.014 * DTMULT, 0, 1)
            local mode, alpha_mode = love.graphics.getBlendMode()
            love.graphics.setBlendMode("add")
            Draw.setColor(1, 1, 1, self.full_screen_glow * 0.85)
            love.graphics.rectangle("fill", fill_x, fill_y, fill_w, fill_h)
            love.graphics.setBlendMode(mode, alpha_mode)
            Draw.setColor(1, 1, 1, 1)
        end

        if self.t >= 450 then
            Draw.setColor(COLORS.white, self.ds2)
            love.graphics.rectangle("fill", fill_x, fill_y, fill_w, fill_h)
        end

        if self.t >= 520 then
            Draw.setColor(COLORS.black, self.ds3)
            love.graphics.rectangle("fill", fill_x, fill_y, fill_w, fill_h)
        end

        if self.t >= 300 and self.fountain then
            self.fountain.target_color = { 1, 1, 1 }
            self.fountain.color_timer = 999
        end

        Draw.setColor(1, 1, 1, 1)
    end

    world:addChild(event)

    cutscene:wait(99)
end
