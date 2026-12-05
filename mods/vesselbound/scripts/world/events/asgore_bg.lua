---@class AsgoreBG : Event
local AsgoreBG, super = Class(Event)

function AsgoreBG:init(data)
    super.init(self, data)

    self.wave_timer = 0
    self.bg_opacity = 1
    self.is_fading_out = false

    self.spawning_enabled = true
    self.spawn_accumulator = 0
    self.ember_list = {}

    self.ember_canvas = love.graphics.newCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)
    self.ember_canvas:setFilter("nearest", "nearest")

    self.pixel_shader = love.graphics.newShader([[
        extern vec2 size;
        extern number factor;

        vec4 effect(vec4 color, Image img, vec2 texture_coords, vec2 pixel_coords) {
            vec2 tc = floor(texture_coords * size / factor) * factor / size;
            return Texel(img, tc) * color;
        }
    ]])

    self.pixel_shader:send("size", {SCREEN_WIDTH, SCREEN_HEIGHT})
    self.pixel_shader:send("factor", 2)

    self:setPosition(0, 0)
    self:setParallax(0, 0)
end

function AsgoreBG:onAdd(parent)
    super.onAdd(self, parent)

    self:setLayer(WORLD_LAYERS["bottom"])

    local bg_controller = self
    local ember_renderer = Object(0, 0)
    ember_renderer:setParallax(0, 0)
    ember_renderer:setLayer((WORLD_LAYERS["objects"] or 0.4) + 0.05)

    function ember_renderer:draw()
        bg_controller:drawEmbers()
    end

    parent:addChild(ember_renderer)
    self.ember_renderer = ember_renderer
end

function AsgoreBG:onRemove(parent)
    super.onRemove(self, parent)
    if self.ember_renderer then
        self.ember_renderer:remove()
    end
end

function AsgoreBG:update()
    super.update(self)

    self.wave_timer = self.wave_timer + DTMULT

    if self.is_fading_out then
        self.bg_opacity = self.bg_opacity - 0.03 * DTMULT
        if self.bg_opacity < 0.05 then
            self:remove()
            return
        end
    end

    if self.spawning_enabled and not self.is_fading_out then
        self.spawn_accumulator = self.spawn_accumulator + DTMULT
        while self.spawn_accumulator >= 1 do
            self.spawn_accumulator = self.spawn_accumulator - 1
            self:createEmber()
        end
    end

    for index = #self.ember_list, 1, -1 do
        local ember = self.ember_list[index]

        if ember.target_scale > ember.current_scale + 0.1 then
            ember.current_scale = ember.current_scale + 0.03 * DTMULT
        elseif ember.target_scale < ember.current_scale - 0.1 then
            ember.current_scale = ember.current_scale - 0.03 * DTMULT
        end

        ember.velocity_y = ember.velocity_y + ember.upward_accel * DTMULT
        ember.pos_x = ember.pos_x + ember.velocity_x * DTMULT
        ember.pos_y = ember.pos_y + ember.velocity_y * DTMULT

        ember.sway_phase = ember.sway_phase + DTMULT
        ember.pos_x = ember.pos_x + math.sin(ember.sway_phase / ember.sway_period) * ember.sway_amp_x * DTMULT
        ember.pos_y = ember.pos_y + math.cos(ember.sway_phase / ember.sway_period) * ember.sway_amp_y * DTMULT

        ember.opacity = ember.opacity - 0.01 * DTMULT
        if ember.opacity < 0.01 then
            table.remove(self.ember_list, index)
        end
    end
end

function AsgoreBG:createEmber()
    table.insert(self.ember_list, {
        pos_x         = -100 + love.math.random() * (SCREEN_WIDTH + 200),
        pos_y         = SCREEN_HEIGHT + 10,
        current_scale = 0.4 + love.math.random() * 0.8,
        target_scale  = 0.2 + love.math.random() * 1.4,
        opacity       = 0.9,
        upward_accel  = -0.1 + love.math.random() * 0.1,
        velocity_x    = 2 - love.math.random() * 4,
        velocity_y    = -1,
        sway_phase    = love.math.random() * 360,
        sway_amp_x    = love.math.random() * 0.5 - 0.25,
        sway_amp_y    = love.math.random() * 0.5 - 0.25,
        sway_period   = 2 + love.math.random() * 4,
    })
end

function AsgoreBG:draw()
    super.draw(self)

    local wave_height_mult = 1.5 + math.sin(self.wave_timer / 20)
    for stripe_index = 0, 9 do
        local stripe_alpha = (0.8 - (stripe_index / 16)) * self.bg_opacity
        
        Draw.setColor(0.65, 0.02, 0.05, stripe_alpha)

        local bottom_y = SCREEN_HEIGHT - (stripe_index * stripe_index * wave_height_mult)
        local top_y = SCREEN_HEIGHT - ((stripe_index + 1) * (stripe_index + 1) * wave_height_mult)

        love.graphics.rectangle("fill", -10, top_y, SCREEN_WIDTH + 20, bottom_y - top_y)
    end

    Draw.setColor(1, 1, 1, 1)
end


function AsgoreBG:drawEmbers()
    local previous_canvas = love.graphics.getCanvas()
    love.graphics.setCanvas(self.ember_canvas)
    love.graphics.clear(0, 0, 0, 0)

    for _, ember in ipairs(self.ember_list) do
        love.graphics.setColor(1, 0.5, 0, ember.opacity)
        love.graphics.circle("fill", ember.pos_x, ember.pos_y, 7 * ember.current_scale)
    end

    love.graphics.setCanvas(previous_canvas)

    local previous_shader = love.graphics.getShader()
    love.graphics.setShader(self.pixel_shader)
    Draw.setColor(1, 1, 1, self.bg_opacity)
    Draw.draw(self.ember_canvas, 0, 0)

    love.graphics.setShader(previous_shader)
    Draw.setColor(1, 1, 1, 1)
end

return AsgoreBG
