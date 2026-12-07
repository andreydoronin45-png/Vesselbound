---@class UTbarrier3D : Event
local UTbarrier3D, super = Class(Event, "utbarrier3d")

UTbarrier3D.TUNNEL_SHADER = love.graphics.newShader([[
    #ifdef GL_ES
    precision highp float;
    #endif

    extern vec2 vanish_point;
    extern vec2 tunnel_half_size;
    extern number twist_amount;
    extern highp number time_sec;

    varying float v_layer_depth;
    varying float v_wall_id;
    varying vec2 v_local_uv;
    varying vec3 v_world_pos;

    vec4 position(mat4 transform_projection, vec4 vertex_position) {
        float layer_idx = vertex_position.z;
        v_layer_depth = layer_idx;
        v_wall_id = VertexTexCoord.x;
        v_local_uv = vec2(VertexTexCoord.y, (layer_idx - 1.0) / 99.0);

        float inv_z = 1.0 / layer_idx;
        float depth_t = clamp((layer_idx - 1.0) / 99.0, 0.0, 1.0);

        float angle = sin(time_sec * 0.45) * twist_amount * (depth_t * 1.4);
        float c = cos(angle);
        float s = sin(angle);
        vec2 rotated_xy = vec2(
            vertex_position.x * c - vertex_position.y * s,
            vertex_position.x * s + vertex_position.y * c
        );

        v_world_pos = vec3(rotated_xy.x, rotated_xy.y, depth_t * 10.0);

        vec2 world_offset = rotated_xy * tunnel_half_size * inv_z;
        float stretch_y = (vertex_position.y < 0.0) ? (-2000.0 * inv_z) : 0.0;

        vec2 screen_pos = vanish_point + world_offset + vec2(0.0, stretch_y);
        return transform_projection * vec4(screen_pos, 0.0, 1.0);
    }
]], [[
    #ifdef GL_ES
    precision highp float;
    #endif

    extern number base_wave_phase;
    extern number is_rainbow_mode;
    extern highp number time_sec;

    varying float v_layer_depth;
    varying float v_wall_id;
    varying vec2 v_local_uv;
    varying vec3 v_world_pos;

    vec3 hsv_to_rgb(vec3 hsv) {
        vec4 coeffs = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
        vec3 p = abs(fract(hsv.xxx + coeffs.xyz) * 6.0 - coeffs.www);
        return hsv.z * mix(coeffs.xxx, clamp(p - coeffs.xxx, 0.0, 1.0), hsv.y);
    }

    vec4 effect(vec4 color, Image tex, vec2 tex_coord, vec2 screen_coords) {
        float phase = -(v_layer_depth * 0.65) + base_wave_phase;
        float depth_t = clamp((v_layer_depth - 1.0) / 99.0, 0.0, 1.0);

        vec3 wave_col;
        if (is_rainbow_mode > 0.5) {
            float hue = fract((phase * 4.0) / 255.0);
            wave_col = hsv_to_rgb(vec3(hue, 1.0, 1.0));
        } else {
            float lum = (sin(phase * 0.08) + 1.0) * 0.5;
            wave_col = vec3(lum);
        }

        vec3 normal = vec3(0.0, 0.0, -1.0);
        if (v_wall_id < 0.5)      normal = vec3( 0.0,  1.0, 0.0); // потолок смотрит вниз
        else if (v_wall_id < 1.5) normal = vec3(-1.0,  0.0, 0.0); // правая стена смотрит влево
        else if (v_wall_id < 2.5) normal = vec3( 0.0, -1.0, 0.0); // пол смотрит вверх
        else                      normal = vec3( 1.0,  0.0, 0.0); // левая стена смотрит вправо

        vec3 light_pos = vec3(
            sin(time_sec * 0.9) * 0.25,
            cos(time_sec * 0.7) * 0.18,
            8.2 + sin(time_sec * 1.3) * 1.2
        );

        vec3 to_light = light_pos - v_world_pos;
        float dist = length(to_light);
        vec3 light_dir = normalize(to_light);

        float diff = max(dot(normal, light_dir), 0.15);
        vec3 view_dir = normalize(vec3(0.0, 0.0, -2.0) - v_world_pos);
        vec3 half_vec = normalize(light_dir + view_dir);
        float spec = pow(max(dot(normal, half_vec), 0.0), 18.0) * 0.45;

        float attenuation = 1.0 / (1.0 + dist * dist * 0.035);
        float light_3d = (0.45 + diff * 0.85 * attenuation) + (spec * attenuation);

        float depth_shade = 1.0 - sin(depth_t * 3.14159265) * 0.25 + (depth_t * depth_t * 0.25);
        vec3 final_rgb = clamp(wave_col * depth_shade * light_3d + vec3(spec * attenuation * 0.35), 0.0, 1.0);

        return vec4(final_rgb, 1.0);
    }
]])

function UTbarrier3D:init(x, y, properties)
    super.init(self, x, y)
    self.properties = properties or {}

    self.total_layers = 100
    self.wave_layers = {}
    self.created_layers = 0

    self.wave_speed = self.properties["speed"] or 0.25
    self.is_rainbow_mode = self.properties["rainbow"] or false
    self.parallax_strength = self.properties["parallax"] or 0.45
    self.twist_amount = self.properties["twist"] or 0.28

    self.pulse_rings = {}
    self.pulse_timer = 0
    self.depth_streaks = {}

    for i = 1, 36 do
        table.insert(self.depth_streaks, {
            z = MathUtils.random(2, 98),
            speed = MathUtils.random(0.55, 1.25),
            wall = MathUtils.randomInt(0, 3),
            pos = MathUtils.random(-0.92, 0.92),
        })
    end

    self.flare_tex = Assets.getTexture("effects/vfx_star_b")
    if self.flare_tex then
        self.flare_tex:setFilter("linear", "linear")
    end

    self.tunnel_mesh = self:buildTunnelMesh(96)
    self.native_hd_active = false
end

function UTbarrier3D:buildTunnelMesh(depth_segments)
    local format = {
        { "VertexPosition", "float", 3 },
        { "VertexTexCoord", "float", 2 },
    }

    local vertices = {}
    local indices = {}

    local corners = {
        { -1.0, -1.0 },
        {  1.0, -1.0 },
        {  1.0,  1.0 },
        { -1.0,  1.0 },
    }

    for iz = 0, depth_segments do
        local t = iz / depth_segments
        local z_layer = 1.0 + (t * t) * 99.0

        for side = 0, 3 do
            local c1 = corners[side + 1]
            local c2 = corners[((side + 1) % 4) + 1]
            table.insert(vertices, { c1[1], c1[2], z_layer, side, 0.0 })
            table.insert(vertices, { c2[1], c2[2], z_layer, side, 1.0 })
        end
    end

    local stride = 8
    for iz = 0, depth_segments - 1 do
        local base = iz * stride
        local next_base = (iz + 1) * stride

        for side = 0, 3 do
            local off = side * 2
            local a = base + off + 1
            local b = base + off + 2
            local c = next_base + off + 1
            local d = next_base + off + 2

            table.insert(indices, a)
            table.insert(indices, b)
            table.insert(indices, c)

            table.insert(indices, b)
            table.insert(indices, d)
            table.insert(indices, c)
        end
    end

    local last = depth_segments * stride
    table.insert(indices, last + 1)
    table.insert(indices, last + 2)
    table.insert(indices, last + 4)
    table.insert(indices, last + 1)
    table.insert(indices, last + 4)
    table.insert(indices, last + 6)

    local mesh = love.graphics.newMesh(format, vertices, "triangles", "static")
    mesh:setVertexMap(indices)
    return mesh
end

function UTbarrier3D:onAdd(parent)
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
        self.created_layers = self.created_layers + 1
        local idx = self.created_layers
        local lx = (idx == 1) and 0 or (self.area_width * 0.5) - (self.area_width / idx)
        local ty = ((idx == 1) and 0 or (self.area_height * 0.5) - (self.area_height / idx)) - (2000 / idx)
        local rx = (self.area_width * 0.5) + (self.area_width / idx)
        local by = (self.area_height * 0.5) + (self.area_height / idx)

        table.insert(self.wave_layers, {
            index = idx,
            x = lx,
            y = ty,
            width = rx - lx,
            height = by - ty,
            wave_phase = -(idx * 0.65)
        })
    end
end

function UTbarrier3D:getParallaxOffset()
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

function UTbarrier3D:getLayerRect(layer, px, py)
    local depth_t = MathUtils.clamp((layer.index - 1) / math.max(1, self.total_layers - 1), 0, 1)
    return layer.x + px * depth_t, layer.y + py * depth_t, layer.width, layer.height, depth_t
end

function UTbarrier3D:getWaveColor(phase)
    if self.is_rainbow_mode then
        local hue = ((phase * 4) % 255) / 255
        return Utils.hsvToRgb(hue, 1, 1)
    else
        local luminance = (math.sin(phase * 0.08) + 1) * 0.5
        return luminance, luminance, luminance
    end
end

function UTbarrier3D:getDepthAt(world_x, world_y)
    local area_w = self.area_width or SCREEN_WIDTH
    local area_h = self.area_height or SCREEN_HEIGHT
    local px, py = self:getParallaxOffset()
    local cx = area_w * 0.5 + px
    local cy = area_h * 0.5 + py

    local half_w = area_w * 0.5
    local half_h = area_h * 0.5

    local dx = math.abs(world_x - cx)
    local dy = world_y - cy

    local zx = (dx > 0.001) and (half_w / dx) or 100.0
    local zy
    if dy < 0 then
        zy = (math.abs(dy) > 0.001) and ((half_h + 2000.0) / math.abs(dy)) or 100.0
    else
        zy = (dy > 0.001) and (half_h / dy) or 100.0
    end

    return MathUtils.clamp(math.min(zx, zy), 1.0, 100.0)
end

function UTbarrier3D:getLightAt(world_x, world_y)
    local current_phase = (#self.wave_layers > 0) and (self.wave_layers[1].wave_phase + 0.65) or 0

    local z_here = self:getDepthAt(world_x, world_y)
    local phase_here = -(z_here * 0.65) + current_phase
    local red, green, blue = self:getWaveColor(phase_here)

    local z_ahead = self:getDepthAt(world_x, world_y - 45)
    local phase_ahead = -(z_ahead * 0.65) + current_phase
    local ahead_r, ahead_g, ahead_b = self:getWaveColor(phase_ahead)

    local ahead_light = (ahead_r + ahead_g + ahead_b) / 3
    return red, green, blue, ahead_light, ahead_r, ahead_g, ahead_b
end
function UTbarrier3D:update()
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

    for _, st in ipairs(self.depth_streaks) do
        local accel = 1.0 + ((100 - st.z) / 100) * 2.2
        st.z = st.z - (st.speed * accel) * DTMULT
        if st.z <= 1.2 then
            st.z = MathUtils.random(75, 100)
            st.pos = MathUtils.random(-0.92, 0.92)
            st.wall = MathUtils.randomInt(0, 3)
        end
    end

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

function UTbarrier3D:onRemove(parent)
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
function UTbarrier3D:project3DPoint(nx, ny, z_layer, center_x, center_y, half_w, half_h, t)
    local inv_z = 1.0 / z_layer
    local depth_t = MathUtils.clamp((z_layer - 1.0) / 99.0, 0, 1)
    local angle = math.sin(t * 0.45) * self.twist_amount * (depth_t * 1.4)
    local c, s = math.cos(angle), math.sin(angle)
    local rx = nx * c - ny * s
    local ry = nx * s + ny * c
    local stretch_y = (ny < 0) and (-2000.0 * inv_z) or 0.0
    return center_x + rx * half_w * inv_z, center_y + ry * half_h * inv_z + stretch_y
end

function UTbarrier3D:renderTunnelCore(is_hd, scale)
    local area_w = self.area_width or SCREEN_WIDTH
    local area_h = self.area_height or SCREEN_HEIGHT
    local px, py = self:getParallaxOffset()
    local center_x = area_w * 0.5 + px
    local center_y = area_h * 0.5 + py
    local prox = self.player_proximity or 0
    local t = Kristal.getTime()

    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, area_w, area_h)

    local current_phase = (#self.wave_layers > 0) and (self.wave_layers[1].wave_phase + 0.65) or 0
    local prev_shader = love.graphics.getShader()

    love.graphics.setShader(UTbarrier3D.TUNNEL_SHADER)
    UTbarrier3D.TUNNEL_SHADER:send("vanish_point", { center_x, center_y })
    UTbarrier3D.TUNNEL_SHADER:send("tunnel_half_size", { area_w * 0.5, area_h * 0.5 })
    UTbarrier3D.TUNNEL_SHADER:send("twist_amount", self.twist_amount)
    UTbarrier3D.TUNNEL_SHADER:send("time_sec", t)
    UTbarrier3D.TUNNEL_SHADER:send("base_wave_phase", current_phase)
    UTbarrier3D.TUNNEL_SHADER:send("is_rainbow_mode", self.is_rainbow_mode and 1.0 or 0.0)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(self.tunnel_mesh, 0, 0)
    love.graphics.setShader(prev_shader)

    love.graphics.setBlendMode("add")
    if is_hd then
        love.graphics.setLineStyle("smooth")
        love.graphics.setLineWidth(1.5 / math.max(1, scale or 1))
    else
        love.graphics.setLineWidth(2)
    end

    for _, st in ipairs(self.depth_streaks) do
        local nx, ny
        if st.wall == 0 then nx, ny = st.pos, -1.0
        elseif st.wall == 1 then nx, ny = 1.0, st.pos
        elseif st.wall == 2 then nx, ny = st.pos, 1.0
        else nx, ny = -1.0, st.pos end

        local z_front = math.max(1.0, st.z - 2.2)
        local x1, y1 = self:project3DPoint(nx, ny, st.z, center_x, center_y, area_w * 0.5, area_h * 0.5, t)
        local x2, y2 = self:project3DPoint(nx, ny, z_front, center_x, center_y, area_w * 0.5, area_h * 0.5, t)
        local alpha = MathUtils.clamp((100 - st.z) / 85, 0, 0.75)

        love.graphics.setColor(0.85, 0.96, 1.0, alpha)
        love.graphics.line(x1, y1, x2, y2)
    end
    love.graphics.setLineStyle("rough")
    love.graphics.setLineWidth(1)
    love.graphics.setBlendMode("alpha")

    if self.flare_tex and #self.wave_layers > 0 then
        local deep_layer = self.wave_layers[#self.wave_layers]
        local dr, dg, db = self:getWaveColor(deep_layer.wave_phase)
        local core_brightness = (dr + dg + db) / 3

        if core_brightness > 0.15 then
            local fw = self.flare_tex:getWidth()
            local fh = self.flare_tex:getHeight()
            local fixed_cx = center_x + 2
            local fixed_cy = (area_h * 0.5) - 24

            love.graphics.setBlendMode("add")

            local pulse1 = 0.75 + core_brightness * 0.35 + (prox * 0.15)
            local scale1 = (area_w / fw) * 0.85 * pulse1
            local angle1 = math.sin(t * 0.75) * 0.14
            local alpha1 = MathUtils.clamp(core_brightness * (0.75 + prox * 0.25), 0, 1)

            love.graphics.setColor(dr, dg, db, alpha1)
            love.graphics.draw(self.flare_tex, fixed_cx, fixed_cy, angle1, scale1, scale1, fw * 0.5, fh * 0.5)

            local pulse2 = 0.70 + math.cos(t * 1.4) * 0.15 + (prox * 0.12)
            local scale2 = (area_w / fw) * 0.62 * pulse2
            local angle2 = (math.pi * 0.25) - math.sin(t * 0.95) * 0.18
            local alpha2 = MathUtils.clamp(core_brightness * (0.55 + prox * 0.25), 0, 1)

            love.graphics.setColor(dr, dg, db, alpha2)
            love.graphics.draw(self.flare_tex, fixed_cx, fixed_cy, angle2, scale2, scale2, fw * 0.5, fh * 0.5)

            love.graphics.setBlendMode("alpha")
        end
    end
end

function UTbarrier3D:drawNativeHD(ox, oy, scale)
    self.native_hd_active = true

    local cam_x, cam_y = 0, 0
    if Game.world and Game.world.camera then
        cam_x, cam_y = Game.world.camera:getOffset()
    end

    love.graphics.push("all")
    love.graphics.translate(ox + cam_x * scale, oy + cam_y * scale)
    love.graphics.scale(scale, scale)
    love.graphics.setScissor(ox, oy, SCREEN_WIDTH * scale, SCREEN_HEIGHT * scale)

    self:renderTunnelCore(true, scale)

    love.graphics.setScissor()
    love.graphics.pop()
end

function UTbarrier3D:draw()
    super.draw(self)

    if not self.native_hd_active then
        self:renderTunnelCore(false, 1)
    end

    local prox = self.player_proximity or 0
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

        love.graphics.setBlendMode("alpha")
    end

    Draw.setColor(1, 1, 1, 1)
end

return UTbarrier3D
