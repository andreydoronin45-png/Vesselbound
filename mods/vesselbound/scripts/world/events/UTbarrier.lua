local UTbarrier, super = Class(Event, "utbarrier")

function UTbarrier:init(x, y, properties)
    super.init(self, x, y)
    self.properties = properties or {}

    self.total_layers = 100
    self.wave_layers = {}
    self.created_layers = 0

    self.wave_speed = self.properties["speed"] or 0.25
    self.is_rainbow_mode = self.properties["rainbow"] or false
    self.parallax_strength = self.properties["parallax"] or 0.35
    self.pulse_rings = {}
    self.pulse_timer = 0
    self.flare_tex = Assets.getTexture("effects/vfx_star_b")
    if self.flare_tex then
        self.flare_tex:setFilter("linear", "linear")
    end
end

function UTbarrier:onAdd(parent)
    super.onAdd(self, parent)

    self:setPosition(0, 0)
    self:setLayer(WORLD_LAYERS["bottom"])

    if Game.world and Game.world.map and Game.world.map.width then
        self.area_width = Game.world.map.width * Game.world.map.tile_width
        self.area_height = Game.world.map.height * Game.world.map.tile_height
    else
        self.area_width = SCREEN_WIDTH
        self.area_height = SCREEN_HEIGHT
    end

    for _ = 1, self.total_layers do
        self:createWaveLayer()
    end
end

function UTbarrier:createWaveLayer()
    if self.created_layers >= self.total_layers then return end

    self.created_layers = self.created_layers + 1
    local layer_index = self.created_layers

    local left_x, top_y
    if layer_index == 1 then
        left_x = 0
        top_y = 0
    else
        left_x = (self.area_width * 0.5) - (self.area_width / layer_index)
        top_y = (self.area_height * 0.5) - (self.area_height / layer_index)
    end

    local vertical_stretch = 2000 / layer_index
    top_y = top_y - vertical_stretch

    local right_x = (self.area_width * 0.5) + (self.area_width / layer_index)
    local bottom_y = (self.area_height * 0.5) + (self.area_height / layer_index)

    table.insert(self.wave_layers, {
        index = layer_index,
        x = left_x,
        y = top_y,
        width = right_x - left_x,
        height = bottom_y - top_y,
        wave_phase = -(layer_index * 0.65)
    })
end

function UTbarrier:getParallaxOffset()
    if not (Game.world and Game.world.camera) then
        return 0, 0
    end
    local area_w = self.area_width or SCREEN_WIDTH
    local area_h = self.area_height or SCREEN_HEIGHT
    local cam_x, cam_y = Game.world.camera:getPosition()

    local dx = (cam_x - area_w * 0.5) * self.parallax_strength
    local raw_dy = (cam_y - area_h * 0.5) * (self.parallax_strength * 0.35)
    local dy = MathUtils.clamp(raw_dy, -area_h * 0.25, 0)

    return dx, dy
end

function UTbarrier:getLayerRect(layer, px, py)
    local depth_t = MathUtils.clamp((layer.index - 1) / math.max(1, self.total_layers - 1), 0, 1)
    local shift_x = px * depth_t
    local shift_y = py * depth_t
    return layer.x + shift_x, layer.y + shift_y, layer.width, layer.height, depth_t
end

function UTbarrier:getWaveColor(phase)
    if self.is_rainbow_mode then
        local hue = ((phase * 4) % 255) / 255
        return Utils.hsvToRgb(hue, 1, 1)
    else
        local luminance = (math.sin(phase * 0.08) + 1) * 0.5
        return luminance, luminance, luminance
    end
end

function UTbarrier:getLightAt(world_x, world_y)
    local red, green, blue = 0, 0, 0
    local ahead_r, ahead_g, ahead_b = 0, 0, 0
    local px, py = self:getParallaxOffset()

    for _, layer in ipairs(self.wave_layers) do
        local lx, ly, lw, lh = self:getLayerRect(layer, px, py)
        if world_x >= lx and (lx + lw) >= world_x then
            if world_y >= ly and (ly + lh) >= world_y then
                red, green, blue = self:getWaveColor(layer.wave_phase)
            end
            if (world_y - 45) >= ly and (ly + lh) >= (world_y - 45) then
                ahead_r, ahead_g, ahead_b = self:getWaveColor(layer.wave_phase)
            end
        end
    end

    local ahead_light = (ahead_r + ahead_g + ahead_b) / 3
    return red, green, blue, ahead_light, ahead_r, ahead_g, ahead_b
end

function UTbarrier:update()
    super.update(self)

    if Game.world then
        for _, entity in ipairs(Game.world.children) do
            if entity:includes(Character) and not entity:getFX("barrier_light") then
                entity:addFX(BarrierLightFX(), "barrier_light")
            end

            if entity:includes(TileLayer) and not entity:getFX("barrier_tile_light") then
                entity:addFX(BarrierTileFX(), "barrier_tile_light")
            end

            local is_ui_entity = false
            if HealthBar and entity:includes(HealthBar) then is_ui_entity = true end
            if DarkMenu and entity:includes(DarkMenu) then is_ui_entity = true end
            if Textbox and entity:includes(Textbox) then is_ui_entity = true end

            if is_ui_entity and not entity:getFX("barrier_ui_light") then
                entity:addFX(BarrierUIFX(), "barrier_ui_light")
            end
        end

        local ui_targets = {
            Game.world.menu,
            Game.world.menu and Game.world.menu.box,
            Game.world.healthbar,
            Game.world.cutscene and Game.world.cutscene.textbox
        }

        for _, ui_obj in ipairs(ui_targets) do
            if ui_obj and not ui_obj:getFX("barrier_ui_light") then
                ui_obj:addFX(BarrierUIFX(), "barrier_ui_light")
            end
        end

        if Game.world.healthbar and Game.world.healthbar.action_boxes then
            for _, box in ipairs(Game.world.healthbar.action_boxes) do
                if box and not box:getFX("barrier_ui_light") then
                    box:addFX(BarrierUIFX(), "barrier_ui_light")
                end
            end
        end
    end

    for _, layer in ipairs(self.wave_layers) do
        layer.wave_phase = layer.wave_phase + (DTMULT * self.wave_speed)
    end

    local area_w = self.area_width or SCREEN_WIDTH
    local area_h = self.area_height or SCREEN_HEIGHT
    local px, py = self:getParallaxOffset()
    local center_x = area_w * 0.5 + px
    local center_y = area_h * 0.5 + py

    local proximity = 0
    if Game.world and Game.world.player then
        local dist_y = math.max(0, Game.world.player.y - 640)
        proximity = MathUtils.clamp(1 - (dist_y / 160), 0, 1)
    end
    self.player_proximity = proximity

    self.pulse_rings = self.pulse_rings or {}
    self.pulse_timer = (self.pulse_timer or 0) - DTMULT * (1 + proximity * 1.5)
    if self.pulse_timer <= 0 then
        self.pulse_timer = MathUtils.random(45, 85)
        table.insert(self.pulse_rings, {
            scale = 0.04,
            speed = 0.018 + proximity * 0.012,
            alpha = 0.35 + proximity * 0.25
        })
    end

    for i = #self.pulse_rings, 1, -1 do
        local ring = self.pulse_rings[i]
        ring.scale = ring.scale + ring.speed * DTMULT
        ring.speed = ring.speed * (1 + 0.025 * DTMULT)
        ring.alpha = ring.alpha - 0.008 * DTMULT
        if ring.alpha <= 0 or ring.scale >= 1.3 then
            table.remove(self.pulse_rings, i)
        end
    end
end

function UTbarrier:onRemove(parent)
    super.onRemove(self, parent)

    if Game.world then
        for _, entity in ipairs(Game.world.children) do
            if entity:getFX("barrier_light") then entity:removeFX("barrier_light") end
            if entity:getFX("barrier_tile_light") then entity:removeFX("barrier_tile_light") end
            if entity:getFX("barrier_ui_light") then entity:removeFX("barrier_ui_light") end
        end

        local ui_targets = {
            Game.world.menu,
            Game.world.menu and Game.world.menu.box,
            Game.world.healthbar,
            Game.world.cutscene and Game.world.cutscene.textbox
        }

        for _, ui_obj in ipairs(ui_targets) do
            if ui_obj and ui_obj:getFX("barrier_ui_light") then
                ui_obj:removeFX("barrier_ui_light")
            end
        end

        if Game.world.healthbar and Game.world.healthbar.action_boxes then
            for _, box in ipairs(Game.world.healthbar.action_boxes) do
                if box and box:getFX("barrier_ui_light") then
                    box:removeFX("barrier_ui_light")
                end
            end
        end
    end
end

function UTbarrier:draw()
    super.draw(self)

    local area_w = self.area_width or SCREEN_WIDTH
    local area_h = self.area_height or SCREEN_HEIGHT
    local px, py = self:getParallaxOffset()
    local center_x = area_w * 0.5 + px
    local center_y = area_h * 0.5 + py
    local prox = self.player_proximity or 0

    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, area_w, area_h)

    for _, layer in ipairs(self.wave_layers) do
        local lx, ly, lw, lh, depth_t = self:getLayerRect(layer, px, py)
        local red, green, blue = self:getWaveColor(layer.wave_phase)

        local depth_shade = 1.0 - math.sin(depth_t * math.pi) * 0.28 + (depth_t * depth_t * 0.25)
        local r = MathUtils.clamp(red * depth_shade, 0, 1)
        local g = MathUtils.clamp(green * depth_shade, 0, 1)
        local b = MathUtils.clamp(blue * depth_shade, 0, 1)

        Draw.setColor(r, g, b, 1)
        love.graphics.rectangle("fill", math.floor(lx), math.floor(ly), math.ceil(lw), math.ceil(lh))
    end

    if #self.wave_layers > 0 then
        local deep_layer = self.wave_layers[#self.wave_layers]
        local dr, dg, db = self:getWaveColor(deep_layer.wave_phase)
        local core_brightness = (dr + dg + db) / 3

        if core_brightness > 0.2 then
            local t = Kristal.getTime()
            local dlx, dly, dlw, dlh = self:getLayerRect(deep_layer, px, py)
            local ray_origin_x = dlx + dlw * 0.5
            local ray_origin_y = dly + dlh * 0.5

            local ray_angles = {
                -math.pi * 0.5 - 0.38,  
                -math.pi * 0.5 + 0.38,  
                -0.25,                 
                math.pi + 0.25,        
                math.pi * 0.5 - 0.42,   
                math.pi * 0.5 + 0.42    
            }

            local length_x = area_w * 0.65
            local length_y = area_h * 0.75

            love.graphics.setBlendMode("add")

            for r_idx, base_a in ipairs(ray_angles) do
                local angle = base_a + math.sin(t * 0.45 + r_idx * 1.3) * 0.08
                local spread = 0.08 + math.sin(t * 1.1 + r_idx * 1.7) * 0.02
                local ray_alpha = core_brightness * (0.045 + 0.025 * math.sin(t * 1.8 + r_idx))

                local x1 = ray_origin_x + math.cos(angle - spread) * length_x
                local y1 = ray_origin_y + math.sin(angle - spread) * length_y
                local x2 = ray_origin_x + math.cos(angle + spread) * length_x
                local y2 = ray_origin_y + math.sin(angle + spread) * length_y

                Draw.setColor(dr, dg, db, ray_alpha)
                love.graphics.polygon("fill", ray_origin_x, ray_origin_y, x1, y1, x2, y2)
            end

            love.graphics.setBlendMode("alpha")
        end
    end

    if self.flare_tex and #self.wave_layers > 0 then
        local deep_layer = self.wave_layers[#self.wave_layers]
        local dr, dg, db = self:getWaveColor(deep_layer.wave_phase)
        local core_brightness = (dr + dg + db) / 3

        if core_brightness > 0.15 then
            local t = Kristal.getTime()
            local fw = self.flare_tex:getWidth()
            local fh = self.flare_tex:getHeight()

            local fixed_cx = center_x + 2
            local fixed_cy = (area_h * 0.5) - 24

            love.graphics.setBlendMode("add")

            local pulse1 = 0.75 + core_brightness * 0.35 + (prox * 0.15)
            local scale1 = (area_w / fw) * 0.85 * pulse1
            local angle1 = math.sin(t * 0.75) * 0.14
            local alpha1 = MathUtils.clamp(core_brightness * (0.75 + prox * 0.25), 0, 1)

            Draw.setColor(dr, dg, db, alpha1)
            love.graphics.draw(self.flare_tex, fixed_cx, fixed_cy, angle1, scale1, scale1, fw * 0.5, fh * 0.5)

            local pulse2 = 0.70 + math.cos(t * 1.4) * 0.15 + (prox * 0.12)
            local scale2 = (area_w / fw) * 0.62 * pulse2
            local angle2 = (math.pi * 0.25) - math.sin(t * 0.95) * 0.18
            local alpha2 = MathUtils.clamp(core_brightness * (0.55 + prox * 0.25), 0, 1)

            Draw.setColor(dr, dg, db, alpha2)
            love.graphics.draw(self.flare_tex, fixed_cx, fixed_cy, angle2, scale2, scale2, fw * 0.5, fh * 0.5)

            love.graphics.setBlendMode("alpha")
        end
    end

    if self.pulse_rings then
        love.graphics.setLineWidth(2)
        for _, ring in ipairs(self.pulse_rings) do
            local rw = area_w * ring.scale
            local rh = area_h * ring.scale
            Draw.setColor(1, 1, 1, ring.alpha)
            love.graphics.rectangle("line", center_x - rw * 0.5, center_y - rh * 0.5, rw, rh)
        end
        love.graphics.setLineWidth(1)
    end

    if prox > 0.82 and Game.world and Game.world.player then
        local edge_prox = (prox - 0.82) / 0.18
        local t = Kristal.getTime()
        local pl_x = Game.world.player.x
        love.graphics.setBlendMode("add")

        for s = 1, 3 do
            local glow_w = (90 + s * 45) * (0.6 + edge_prox * 0.4)
            local glow_h = 8 + s * 6
            local glow_alpha = edge_prox * (0.14 / s) * (0.85 + 0.15 * math.sin(t * 2.5 + s))
            Draw.setColor(0.85, 0.95, 1.0, glow_alpha)
            love.graphics.rectangle("fill", math.floor(pl_x - glow_w * 0.5), math.floor(640 - glow_h * 0.5), math.ceil(glow_w), math.ceil(glow_h))
        end

        for w_idx = 1, 7 do
            local cycle = (t * (0.45 + (w_idx % 3) * 0.12) + w_idx * 0.37) % 1
            local wx = pl_x + math.sin(w_idx * 2.1 + t * 0.8) * (36 * (0.4 + edge_prox * 0.6))
            local wy = 642 - cycle * (75 + edge_prox * 45)
            local wh = 6 + math.sin(cycle * math.pi) * 10
            local w_alpha = math.sin(cycle * math.pi) * edge_prox * 0.35

            Draw.setColor(0.9, 0.97, 1.0, w_alpha)
            love.graphics.rectangle("fill", math.floor(wx), math.floor(wy), 2, math.ceil(wh))
        end

        love.graphics.setBlendMode("alpha")
    end

    Draw.setColor(1, 1, 1, 1)
end

return UTbarrier
