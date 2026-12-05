local UTbarrier, super = Class(Event, "utbarrier")

function UTbarrier:init(x, y, properties)
    super.init(self, x, y)
    self.properties = properties or {}

    self.total_layers = 100
    self.wave_layers = {}
    self.created_layers = 0

    self.wave_speed = self.properties["speed"] or 0.25
    self.is_rainbow_mode = self.properties["rainbow"] or false
end

function UTbarrier:onAdd(parent)
    super.onAdd(self, parent)

    self:setPosition(0, 0)
    self:setLayer(WORLD_LAYERS["bottom"])

    if Game.world and Game.world.map then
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

    for _, layer in ipairs(self.wave_layers) do
        if world_x >= layer.x and world_x <= (layer.x + layer.width) and
           world_y >= layer.y and world_y <= (layer.y + layer.height) then
            red, green, blue = self:getWaveColor(layer.wave_phase)
        end
    end

    return red, green, blue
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
            if HealthBar and entity:includes(HealthBar) then
                is_ui_entity = true
            end
            if DarkMenu and entity:includes(DarkMenu) then
                is_ui_entity = true
            end
            if Textbox and entity:includes(Textbox) then
                is_ui_entity = true
            end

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
end

function UTbarrier:onRemove(parent)
    super.onRemove(self, parent)

    if Game.world then
        for _, entity in ipairs(Game.world.children) do
            if entity:getFX("barrier_light") then
                entity:removeFX("barrier_light")
            end
            if entity:getFX("barrier_tile_light") then
                entity:removeFX("barrier_tile_light")
            end
            if entity:getFX("barrier_ui_light") then
                entity:removeFX("barrier_ui_light")
            end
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

    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, self.area_width, self.area_height)

    for _, layer in ipairs(self.wave_layers) do
        local red, green, blue = self:getWaveColor(layer.wave_phase)
        Draw.setColor(red, green, blue, 1)
        love.graphics.rectangle("fill", layer.x, layer.y, layer.width, layer.height)
    end

    Draw.setColor(1, 1, 1, 1)
end

return UTbarrier
