local KnightBoxSplitter, super = Class(Wave)

local SCALE = 1.4
local WIDTH = math.floor(140 * SCALE)
local HEIGHT = math.floor(140 * SCALE)
local SURF_SIZE = math.floor(240 * SCALE)
local HALF_SURF = SURF_SIZE / 2
local POSE_STEP = 0.083
local PULL_FACTOR = 0.65

local function drawAdditive(sprite)
    function sprite:draw()
        local mode, alpha = love.graphics.getBlendMode()
        love.graphics.setBlendMode("add", "alphamultiply")
        Sprite.draw(self)
        love.graphics.setBlendMode(mode, alpha)
    end
end

local function easeOutCubic(t)
    t = MathUtils.clamp(t, 0, 1)
    return 1 - math.pow(1 - t, 3)
end

local function easeInCubic(t)
    t = MathUtils.clamp(t, 0, 1)
    return t * t * t
end

function KnightBoxSplitter:init()
    super.init(self)
    self.difficulty = math.min(3, math.floor((math.max(1, Game.battle.turn_count) - 1) / 2))
    self.time = 11.5
    self:setArenaSize(WIDTH, HEIGHT)

    self.tracked_effects = {}
    self.active_stars = {}
    self.screen_splits = {}

    self.source_surf = love.graphics.newCanvas(SURF_SIZE, SURF_SIZE)
    self.half_box_a = love.graphics.newCanvas(SURF_SIZE, SURF_SIZE)
    self.half_box_b = love.graphics.newCanvas(SURF_SIZE, SURF_SIZE)
    self.surf_initialized = false

    self.split = {
        con = 0,
        timer = 0,
        distance = 0,
        old_distance = 0,
        max_distance = 70 * SCALE,
        split_wait = (self.difficulty == 2) and 4 or 5,
        split_hold = (self.difficulty == 2) and 26 or 30,
        vertical = false,
        diagonal = false,
        angle = 0,
        xoffset = 0,
        yoffset = 0,
        heart_x = 1,
        heart_y = 1,
        v_change = 0,
        h_change = 0,
        base_x = 0,
        base_y = 0,
        base_w = WIDTH,
        base_h = HEIGHT,
        flame_index = 0
    }
end

function KnightBoxSplitter:onArenaEnter()
    self:setArenaSize(WIDTH, HEIGHT)
end

function KnightBoxSplitter:track(object)
    if object then
        self.tracked_effects[#self.tracked_effects + 1] = object
    end
    return object
end

function KnightBoxSplitter:spawnEffect(texture, x, y, layer)
    local effect = self:spawnSprite(texture, x, y, layer or BATTLE_LAYERS["above_bullets"])
    self:track(effect)
    effect:setOrigin(0.5, 0.5)
    return effect
end

function KnightBoxSplitter:setKrisPose(pose, on_left)
    local kris = self.kris
    if not kris or not kris.parent then return end
    kris:setSprite(pose)
    local flip = self.original_flip
    if on_left then flip = not flip end
    kris.sprite.flip_x = flip
    if kris.overlay_sprite then
        local overlay_flip = self.original_overlay_flip
        if on_left then overlay_flip = not overlay_flip end
        kris.overlay_sprite.flip_x = overlay_flip
    end
end

function KnightBoxSplitter:initBoxSurface()
    local arena = Game.battle and Game.battle.arena
    if not arena then return end
    local r, g, b = arena:getColor()

    Draw.pushCanvas(self.source_surf)
    love.graphics.clear(0, 0, 0, 0)

    love.graphics.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", HALF_SURF - WIDTH * 0.5, HALF_SURF - HEIGHT * 0.5, WIDTH, HEIGHT)

    love.graphics.setColor(r, g, b, 1)
    love.graphics.setLineWidth(4)
    love.graphics.rectangle("line", HALF_SURF - WIDTH * 0.5, HALF_SURF - HEIGHT * 0.5, WIDTH, HEIGHT)
    love.graphics.setLineWidth(1)
    Draw.popCanvas()

    self.surf_initialized = true
end

function KnightBoxSplitter:bakeSplitSurfaces()
    if not self.surf_initialized then
        self:initBoxSurface()
    end

    local st = self.split
    local deg_angle = st.angle + (st.vertical and 90 or 0)
    if st.diagonal then
        deg_angle = deg_angle + 45
    end
    local rad = math.rad(deg_angle)
    local xmul = math.cos(rad)
    local ymul = math.sin(rad)

    local cut_len = 500 * SCALE
    local xchange = xmul * cut_len
    local ychange = ymul * cut_len
    local xend = st.vertical and cut_len or 0
    local yend = st.vertical and 0 or cut_len
    local xnudge = st.vertical and 1 or 0
    local ynudge = st.vertical and 0 or 1

    local cx = HALF_SURF + st.xoffset
    local cy = HALF_SURF + st.yoffset

    Draw.pushCanvas(self.half_box_a, {stencil = true})
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.stencil(function()
        love.graphics.polygon("fill",
            cx - xchange, cy - ychange,
            cx + xchange, cy + ychange,
            cx + xend, cy + yend
        )
    end, "replace", 1)
    love.graphics.setStencilTest("equal", 0)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(self.source_surf, 0, 0)
    love.graphics.setStencilTest()
    Draw.popCanvas()

    Draw.pushCanvas(self.half_box_b, {stencil = true})
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.stencil(function()
        love.graphics.polygon("fill",
            cx - xchange - xnudge, cy - ychange - ynudge,
            cx + xchange - xnudge, cy + ychange - ynudge,
            cx - xend, cy - yend
        )
    end, "replace", 1)
    love.graphics.setStencilTest("equal", 0)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(self.source_surf, 0, 0)
    love.graphics.setStencilTest()
    Draw.popCanvas()

    local change = TableUtils.pick({-2, -1, 1, 2}) * SCALE
    local deviation
    if st.vertical then
        deviation = change - st.v_change
        st.v_change = change
    else
        deviation = change - st.h_change
        st.h_change = change
    end

    Draw.pushCanvas(self.source_surf, {stencil = true})
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(self.half_box_a, -xmul * deviation, -ymul * deviation)
    love.graphics.draw(self.half_box_b,  xmul * deviation,  ymul * deviation)

    love.graphics.stencil(function()
        local prev_shader = love.graphics.getShader()
        love.graphics.setShader(Kristal.Shaders["Mask"])
        love.graphics.draw(self.half_box_a, -xmul * deviation, -ymul * deviation)
        love.graphics.draw(self.half_box_b,  xmul * deviation,  ymul * deviation)
        love.graphics.setShader(prev_shader)
    end, "replace", 1)

    love.graphics.setStencilTest("greater", 0)
    local abs_dev = (95 * SCALE) + math.abs(deviation)
    love.graphics.setLineWidth(2)
    love.graphics.setColor(0.25, 0.25, 0.25, 0.9)
    love.graphics.line(
        cx - (xmul * abs_dev), cy - (ymul * abs_dev),
        cx + (xmul * abs_dev), cy + (ymul * abs_dev)
    )
    love.graphics.setLineWidth(1)
    love.graphics.setStencilTest()
    Draw.popCanvas()
end
function KnightBoxSplitter:spawnScreenSplitEffect(cx, cy, vertical, diagonal, angle_deg, xoffset, yoffset)
    table.insert(self.screen_splits, {
        timer = 0,
        cx = cx,
        cy = cy,
        vertical = vertical,
        diagonal = diagonal,
        angle = angle_deg,
        xoffset = xoffset,
        yoffset = yoffset
    })
end

function KnightBoxSplitter:triggerSplit(vertical, diagonal, xoffset, yoffset, angle_deg)
    local arena = Game.battle and Game.battle.arena
    local soul = Game.battle and Game.battle.soul
    if not arena or not soul then return end

    local st = self.split
    if st.con == 0 then
        st.base_x, st.base_y = arena:getCenter()
        st.base_w, st.base_h = arena.width, arena.height
    end

    for i = #self.active_stars, 1, -1 do
        local s = self.active_stars[i]
        if s and not s:isRemoved() then
            s.damage = 0
            s.can_graze = false
            self.timer:tween(0.15, s, {alpha = 0}, "linear", function()
                if s.parent then s:remove() end
            end)
        end
        table.remove(self.active_stars, i)
    end

    st.vertical = vertical
    st.diagonal = diagonal
    st.xoffset = xoffset
    st.yoffset = yoffset
    st.angle = angle_deg
    st.timer = 0
    st.distance = 0
    st.old_distance = 0
    st.con = 2

    local cut_x = st.base_x + xoffset
    local cut_y = st.base_y + yoffset

    if diagonal then
        local heart_dir = math.deg(MathUtils.angle(cut_x, cut_y, soul.x, soul.y))
        local ref_angle = angle_deg + (vertical and 45 or -45)
        local diff = math.abs(((ref_angle - heart_dir + 180) % 360) - 180)
        if diff < 90 then
            st.heart_x = 1
            st.heart_y = vertical and -1 or 1
        else
            st.heart_x = -1
            st.heart_y = vertical and 1 or -1
        end
    else
        st.heart_x = (soul.x < cut_x) and -1 or 1
        st.heart_y = (soul.y < cut_y) and -1 or 1
    end

    self:bakeSplitSurfaces()
    self:spawnScreenSplitEffect(st.base_x, st.base_y, vertical, diagonal, angle_deg, xoffset, yoffset)

    Assets.playSound("explosion", 0.85, 1.25)
    Assets.playSound("chargeshot_charge", 0.8, 1.35)

    local bullet_count = 15
    local bullet_range = 144 * SCALE
    local total = bullet_count
    local odd = false
    if (bullet_count % 2) == 1 then
        odd = true
        total = total + 1
    end

    local flip = TableUtils.pick({true, false})
    local true_angle_deg = vertical and (angle_deg + 90) or angle_deg
    local rad_true = math.rad(true_angle_deg)

    local xrange = math.cos(rad_true) * bullet_range
    local yrange = math.sin(rad_true) * bullet_range
    local xshift = xrange / ((total / 2) - 1)
    local yshift = yrange / ((total / 2) - 1)
    local xstart = cut_x - (xrange / 2)
    local ystart = cut_y - (yrange / 2)

    local weight = 0
    local diag_dir = 0
    local batch_stars = {}

    for i = 0, bullet_count - 1 do
        if not diagonal and i == (total / 2) then
            xstart = cut_x - (xrange / 2)
            ystart = cut_y - (yrange / 2)
            if odd then
                xstart = xstart + (xshift / 2)
                ystart = ystart + (yshift / 2)
            end
            weight = 0
            flip = not flip
        end

        if weight == 0 then
            weight = TableUtils.pick({-2, -1, 1, 2})
        end

        local spd_flag = (weight < 0) and 1 or 0
        local bx = diagonal and cut_x or xstart
        local by = diagonal and cut_y or ystart

        local dir_deg = 0
        if diagonal then
            dir_deg = diag_dir
            diag_dir = diag_dir + (360 / bullet_count)
        elseif vertical then
            dir_deg = flip and 180 or 0
        else
            dir_deg = flip and 90 or -90
        end

        local star = self:spawnBullet("knight_explosion_star", bx, by, math.rad(dir_deg), 1.5)
        if star then
            star.remove_offscreen = false
            star.layer = BATTLE_LAYERS["above_bullets"] + 1
            star.target_top_speed = ((spd_flag == 1 and 4.2 or 2.2) + MathUtils.random(-0.2, 0.2)) * math.sqrt(SCALE)
            star.accel_step = ((spd_flag == 1) and 0.22 or 0.08) * math.sqrt(SCALE)
            star.is_released = false

            table.insert(batch_stars, star)
            table.insert(self.active_stars, star)
            self:track(star)
        end

        if math.abs(weight) == 1 then
            weight = TableUtils.pick({1, 2}) * (weight > 0 and -1 or 1)
        else
            weight = weight > 0 and (weight - 1) or (weight + 1)
        end

        xstart = xstart + xshift
        ystart = ystart + yshift
    end

    self.timer:after(7 / 30, function()
        for _, star in ipairs(batch_stars) do
            if star and not star:isRemoved() then
                star.is_released = true
            end
        end
    end)
end

function KnightBoxSplitter:performSlash(vertical, diagonal, slash_count)
    local arena = Game.battle and Game.battle.arena
    if not arena then return end

    local st = self.split
    local cx = (st.con > 0) and st.base_x or arena.x
    local cy = (st.con > 0) and st.base_y or arena.y

    local angle_offset = MathUtils.random(-12, 12)
    local xoffset, yoffset = 0, 0
    local base_deg = 0

    if diagonal then
        base_deg = ((slash_count % 2) == 1) and -45 or 45
        vertical = ((slash_count % 2) == 1)
        xoffset = MathUtils.random(-2, 2) * 2 * SCALE
        yoffset = MathUtils.random(-2, 2) * 2 * SCALE
    elseif vertical then
        base_deg = ((slash_count % 2) == 1) and -90 or 90
        xoffset = MathUtils.random(-8, 8) * 2 * SCALE
    else
        yoffset = MathUtils.random(-8, 8) * 2 * SCALE
    end

    local final_deg = base_deg + angle_offset
    local warn_rad = math.rad(final_deg)
    local flip_spin = TableUtils.pick({-1, 1})

    Assets.playSound("knight_drawpower", 1.0, 1.3)

    local warning = self:track(Sprite("bullets/explosion_warm_warning", cx + xoffset, cy + yoffset))
    warning:setOrigin(0.5, 0.5)
    warning.layer = BATTLE_LAYERS["above_bullets"]
    warning.rotation = warn_rad + math.rad(-15 * flip_spin)
    warning:setScale(0.1, 1.2 * SCALE)
    warning:setColor(1, 0.15, 0.15)
    Game.battle:addChild(warning)

    self.timer:tween(1.0, warning, {
        rotation = warn_rad,
        scale_x = 4.5 * SCALE,
        scale_y = 0.05
    }, "out-cubic")

    self.timer:after(0.75, function()
        if self.kris and self.kris.parent then
            local on_left = self.kris.x < cx
            self:setKrisPose("attack_5", on_left)
        end
    end)

    self.timer:after(1.0, function()
        if warning.parent then warning:remove() end
        if not Game.battle or not Game.battle.arena then return end

        if self.kris and self.kris.parent then
            local on_left = self.kris.x < cx
            for f = 6, 9 do
                self.timer:after((f - 6) * POSE_STEP, function()
                    self:setKrisPose("attack_" .. f, on_left)
                end)
            end
        end

        local slash = self:track(self:spawnBullet("knight_explosion_slash", cx + xoffset, cy + yoffset))
        slash.rotation = warn_rad + math.pi * 0.5
        slash:setOrigin(0.5, 0.5)
        slash:setScale(3.2 * SCALE, 2.0 * SCALE)
        slash.layer = BATTLE_LAYERS["above_bullets"] + 1

        Assets.playSound("knight_slash", 1.15, 0.85 + MathUtils.random(0, 0.2))

        local dirx = math.cos(warn_rad) * (60 * SCALE)
        local diry = math.sin(warn_rad) * (60 * SCALE)
        for i = 0, 15 do
            local spd = MathUtils.random(10, 20) * SCALE
            local d_angle = warn_rad + math.rad(((20 - (spd / SCALE)) * ((i % 2 == 0) and 1 or -1)) * 0.5) + math.pi
            local sx = cx + xoffset + ((i % 2 == 0) and dirx or -dirx)
            local sy = cy + yoffset + ((i % 2 == 0) and diry or -diry)
            if i % 2 == 0 then
                d_angle = d_angle - math.pi
                spd = spd * 0.75
            end

            local mark = self:spawnEffect("effects/explosion_wind", sx, sy, BATTLE_LAYERS["above_bullets"])
            mark:setScale((spd / SCALE) / 12, 0.15 * SCALE)
            mark.rotation = d_angle
            mark.physics = {
                speed = spd,
                direction = d_angle,
                friction = 0.5
            }
            self.timer:tween(0.35, mark, {alpha = 0, scale_x = 0.05}, "out-quad", function()
                if mark.parent then mark:remove() end
            end)
        end

        self.timer:after(4 / 30, function()
            if slash.parent then slash.damage = 0 end
        end)
        self.timer:after(0.45, function()
            if slash.parent then slash:remove() end
        end)

        self.timer:after(st.split_wait / 30, function()
            self:triggerSplit(vertical, diagonal, xoffset, yoffset, angle_offset)
        end)
    end)
end
function KnightBoxSplitter:onStart()
    self:setArenaSize(WIDTH, HEIGHT)
    local arena = Game.battle and Game.battle.arena
    if arena then
        self.layer = BATTLE_LAYERS["below_soul"] or (arena.layer + 1)
        arena.visible = false
        self:initBoxSurface()
    end

    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(true) end

    self.kris = self:getAttackers()[1]
    if self.kris then
        self.original_x, self.original_y = self.kris.x, self.kris.y
        self.original_layer = self.kris.layer
        self.original_flip = self.kris.sprite.flip_x
        self.original_overlay_flip = self.kris.overlay_sprite and self.kris.overlay_sprite.flip_x
        self.kris:setLayer(BATTLE_LAYERS["above_battlers"] + 1)
    end

    self.marker_a = nil
    self.marker_b = nil
    if Assets.getFrames("effects/spr_rk_split_flame_big") or Assets.getTexture("effects/spr_rk_split_flame_big") then
        local flame_layer = BATTLE_LAYERS["below_soul"] or (BATTLE_LAYERS["soul"] - 1)
        self.marker_a = self:spawnEffect("effects/spr_rk_split_flame_big", 0, 0, flame_layer)
        self.marker_b = self:spawnEffect("effects/spr_rk_split_flame_big", 0, 0, flame_layer)
        for _, m in ipairs({self.marker_a, self.marker_b}) do
            m:setScale(2 * SCALE, 2 * SCALE)
            m:setColor(0.5, 0.5, 0.5)
            m.visible = false
            if m.play then m:play(1 / 15, true) end
        end
    end

    local spawn_speed_frames = 40
    if self.difficulty == 0 then
        spawn_speed_frames = 50
    elseif self.difficulty == 1 then
        spawn_speed_frames = 46
    elseif self.difficulty == 2 then
        spawn_speed_frames = 31
    end

    local slash_count = 0
    local diagonal = false

    self.timer:script(function(wait)
        wait(0.2)
        local elapsed = 0
        while elapsed < 9.2 do
            if not Game.battle or not Game.battle.arena then return end

            slash_count = slash_count + 1
            local vertical = (slash_count % 2 == 0)

            local cur_diag = false
            if self.difficulty == 3 then
                cur_diag = diagonal
                diagonal = not diagonal and TableUtils.pick({true, false}) or false
            end

            self:performSlash(vertical, cur_diag, slash_count)

            local wait_sec = spawn_speed_frames / 30
            if self.difficulty == 3 and cur_diag then
                wait_sec = wait_sec + (4 / 30)
            end

            wait(wait_sec)
            elapsed = elapsed + wait_sec

            if self.difficulty <= 2 and spawn_speed_frames > 40 then
                spawn_speed_frames = math.max(40, spawn_speed_frames - 3)
            end
        end

        wait(1.1)
        while self.split.con ~= 0 do
            wait(0)
        end

        wait(0.3)
        self:setFinished()
    end)
end

function KnightBoxSplitter:update()
    super.update(self)

    local st = self.split
    local arena = Game.battle and Game.battle.arena
    local soul = Game.battle and Game.battle.soul

    for i = #self.active_stars, 1, -1 do
        local star = self.active_stars[i]
        if not star or star:isRemoved() then
            table.remove(self.active_stars, i)
        elseif star.is_released then
            star.physics.speed = math.min(star.target_top_speed, star.physics.speed + star.accel_step * DTMULT)
        end
    end

    for i = #self.screen_splits, 1, -1 do
        local ef = self.screen_splits[i]
        ef.timer = ef.timer + DTMULT
        if ef.timer >= 10 then
            table.remove(self.screen_splits, i)
        end
    end

    if not arena or not soul then return end

    if st.con > 0 then
        st.old_distance = st.distance
        st.timer = st.timer + DTMULT
        st.flame_index = st.flame_index + 0.5 * DTMULT

        local half_hold = (st.diagonal and (st.split_hold + 2) or st.split_hold) * 0.5

        if st.con == 2 then
            if st.timer <= half_hold then
                st.distance = easeOutCubic(st.timer / half_hold) * st.max_distance
                local delta = (st.distance - st.old_distance) * PULL_FACTOR

                if st.diagonal then
                    soul.x = soul.x + (delta * st.heart_x * 0.707)
                    soul.y = soul.y + (delta * st.heart_y * 0.707)
                elseif st.vertical then
                    soul.x = soul.x + (delta * st.heart_x)
                else
                    soul.y = soul.y + (delta * st.heart_y)
                end
            else
                st.timer = 0
                st.con = 3
            end
        elseif st.con == 3 then
            if st.timer <= half_hold then
                st.distance = st.max_distance - (easeInCubic(st.timer / half_hold) * st.max_distance)
                local delta = (st.distance - st.old_distance) * PULL_FACTOR

                if st.diagonal then
                    soul.x = soul.x + (delta * st.heart_x * 0.707)
                    soul.y = soul.y + (delta * st.heart_y * 0.707)
                elseif st.vertical then
                    soul.x = soul.x + (delta * st.heart_x)
                else
                    soul.y = soul.y + (delta * st.heart_y)
                end
            else
                st.distance = 0
                st.con = 0

                if self.difficulty == 3 then
                    if st.split_wait > 3 then st.split_wait = st.split_wait - 1 end
                    if st.split_hold > 26 then st.split_hold = st.split_hold - 2 end
                else
                    if st.split_wait > 5 then st.split_wait = st.split_wait - 1 end
                    if st.split_hold > 30 then st.split_hold = st.split_hold - 2 end
                end

                Assets.playSound("impact", 0.9, 1.05)
            end
        end
    end

    local dist_round = math.floor(st.distance + 0.5)
    local cx = (st.con > 0) and st.base_x or arena.x
    local cy = (st.con > 0) and st.base_y or arena.y

    if self.marker_a and self.marker_b then
        local show_markers = (st.distance > 0.5)
        self.marker_a.visible = show_markers
        self.marker_b.visible = show_markers

        if show_markers then
            local m_tex = self.marker_a.texture
            local length_scale = m_tex and (WIDTH / m_tex:getWidth()) or (2 * SCALE)
            local thick_scale = 2 * SCALE
            local inset = 10

            if st.diagonal then
                local sdist = math.max(0, (math.sqrt(0.5) * dist_round) - inset)
                self.marker_a:setScale(length_scale * 1.35, thick_scale)
                self.marker_b:setScale(length_scale * 1.35, thick_scale)
                self.marker_a.rotation = math.rad(st.vertical and -45 or -135)
                self.marker_b.rotation = math.rad(st.vertical and 135 or 45)
                self.marker_a.x = (cx - sdist - 1) + st.xoffset
                self.marker_b.x = (cx + sdist + 3) + st.xoffset
                self.marker_a.y = (cy - sdist - 1) + st.yoffset
                self.marker_b.y = (cy + sdist + 3) + st.yoffset
            elseif st.vertical then
                local d = math.max(0, dist_round - inset)
                self.marker_a:setScale(thick_scale, length_scale)
                self.marker_b:setScale(thick_scale, length_scale)
                self.marker_a.rotation = math.pi * 0.5
                self.marker_b.rotation = -math.pi * 0.5
                self.marker_a.x = (cx - d - 1) + st.xoffset
                self.marker_b.x = (cx + d + 3) + st.xoffset
                self.marker_a.y = (cy - 1) + st.yoffset
                self.marker_b.y = (cy + 3) + st.yoffset
            else
                local d = math.max(0, dist_round - inset)
                self.marker_a:setScale(length_scale, thick_scale)
                self.marker_b:setScale(length_scale, thick_scale)
                self.marker_a.rotation = math.pi
                self.marker_b.rotation = 0
                self.marker_a.y = (cy - d - 1) + st.yoffset
                self.marker_b.y = (cy + d + 3) + st.yoffset
                self.marker_a.x = (cx - 1) + st.xoffset
                self.marker_b.x = (cx + 3) + st.xoffset
            end
        end
    end

    if st.con > 0 and st.distance > 0.5 then
        local splid = st.vertical and st.distance or 0
        local dist = st.vertical and 0 or st.distance
        if st.diagonal then
            splid = math.sqrt(0.5) * st.distance
            dist = splid
        end

        if st.diagonal then
            local box_cx = st.base_x + (splid * st.heart_x)
            local box_cy = st.base_y + (dist * st.heart_y)
            arena:setPosition(box_cx, box_cy)
            arena:setSize(st.base_w, st.base_h)
        elseif st.vertical then
            local half_w = st.base_w * 0.5
            local box_cx = st.base_x + st.heart_x * (half_w * 0.5 + splid)
            arena:setPosition(box_cx, st.base_y)
            arena:setSize(half_w, st.base_h)
        else
            local half_h = st.base_h * 0.5
            local box_cy = st.base_y + st.heart_y * (half_h * 0.5 + dist)
            arena:setPosition(st.base_x, box_cy)
            arena:setSize(st.base_w, half_h)
        end
    else
        arena:setPosition(cx, cy)
        arena:setSize(st.base_w, st.base_h)
    end
end
function KnightBoxSplitter:draw()
    super.draw(self)

    local st = self.split
    local arena = Game.battle and Game.battle.arena
    if not arena or not self.surf_initialized then return end

    local cx = (st.con > 0) and st.base_x or arena.x
    local cy = (st.con > 0) and st.base_y or arena.y

    local splid = st.vertical and st.distance or 0
    local dist = st.vertical and 0 or st.distance
    local deg_angle = st.angle + (st.vertical and 90 or 0)

    if st.diagonal then
        splid = math.sqrt(0.5) * st.distance
        dist = splid
        deg_angle = deg_angle + 45
    end

    love.graphics.setColor(1, 1, 1, 1)
    if st.distance <= 0.5 then
        love.graphics.draw(self.source_surf, cx - HALF_SURF, cy - HALF_SURF)
    else
        local xx1, yy1 = MathUtils.random(-1, 1), MathUtils.random(-1, 1)
        local xx2, yy2 = MathUtils.random(-1, 1), MathUtils.random(-1, 1)

        if st.diagonal and st.vertical then
            love.graphics.draw(self.half_box_a, (cx - splid - HALF_SURF) + xx1, (cy + dist - HALF_SURF) + yy1)
            love.graphics.draw(self.half_box_b, (cx + splid - HALF_SURF) + xx2, (cy - dist - HALF_SURF) + yy2)
        else
            love.graphics.draw(self.half_box_a, (cx - splid - HALF_SURF) + xx1, (cy - dist - HALF_SURF) + yy1)
            love.graphics.draw(self.half_box_b, (cx + splid - HALF_SURF) + xx2, (cy + dist - HALF_SURF) + yy2)
        end
    end

    if st.con > 0 and math.floor(st.distance + 0.5) > 0 then
        local edge_frames = Assets.getFrames("effects/spr_rk_split_flame_edge")
        local edge_tex = Assets.getTexture("effects/spr_rk_split_flame_edge")
        local tex = nil
        if edge_frames and #edge_frames > 0 then
            local frame_idx = (math.floor(st.flame_index) % #edge_frames) + 1
            tex = edge_frames[frame_idx]
        elseif edge_tex then
            tex = edge_tex
        end

        if tex then
            local tw, th = tex:getWidth(), tex:getHeight()
            local ox, oy = tw * 0.5, th * 0.5
            love.graphics.setColor(0.5, 0.5, 0.5, 1)

            local edge_rad = math.rad(deg_angle)
            local target_len = st.diagonal and (WIDTH * 1.35) or (st.vertical and HEIGHT or WIDTH)
            local scale_along = target_len / tw
            local scale_thick = 2 * SCALE

            local inset = 10
            local s_x = math.max(0, splid - inset)
            local s_y = math.max(0, dist - inset)

            if st.diagonal then
                love.graphics.draw(tex, cx - s_x - 1 + st.xoffset, cy - s_y - 1 + st.yoffset, edge_rad + math.pi, scale_along, scale_thick, ox, oy)
                love.graphics.draw(tex, cx + s_x + 2 + st.xoffset, cy + s_y + 2 + st.yoffset, edge_rad,           scale_along, scale_thick, ox, oy)
            elseif st.vertical then
                love.graphics.draw(tex, cx - s_x - 1 + st.xoffset, cy + 2 + st.yoffset, edge_rad + math.pi, scale_along, scale_thick, ox, oy)
                love.graphics.draw(tex, cx + s_x + 2 + st.xoffset, cy + st.yoffset,     edge_rad,           scale_along, scale_thick, ox, oy)
            else
                love.graphics.draw(tex, cx + 2 + st.xoffset, cy - s_y - 1 + st.yoffset, edge_rad + math.pi, scale_along, scale_thick, ox, oy)
                love.graphics.draw(tex, cx + st.xoffset,     cy + s_y + 2 + st.yoffset, edge_rad,           scale_along, scale_thick, ox, oy)
            end
        end
    end

    for _, ef in ipairs(self.screen_splits) do
        local fade = MathUtils.clamp((10 - ef.timer) / 10, 0, 1)
        local rad = math.rad(ef.angle)
        local xmul, ymul = math.cos(rad), math.sin(rad)
        local htimer = (ef.vertical and 0 or ef.timer) * xmul
        local vtimer = (ef.vertical and ef.timer or 0) * ymul

        for _, mult in ipairs({8 * SCALE, 6 * SCALE, 4 * SCALE}) do
            love.graphics.setColor(1, 1, 1, fade * 0.45)
            love.graphics.draw(self.half_box_a, ef.cx - htimer * mult - HALF_SURF, ef.cy - vtimer * mult - HALF_SURF)
            love.graphics.draw(self.half_box_b, ef.cx + htimer * mult - HALF_SURF, ef.cy + vtimer * mult - HALF_SURF)
        end

        local flash_deg = ef.angle + (ef.vertical and 90 or 0) + (ef.diagonal and 45 or 0)
        local flash_len = 250 * SCALE
        love.graphics.push()
        love.graphics.translate(ef.cx + ef.xoffset, ef.cy + ef.yoffset)
        love.graphics.rotate(math.rad(flash_deg))
        love.graphics.setBlendMode("add")
        love.graphics.setColor(1, 1, 1, fade)
        love.graphics.rectangle("fill", -flash_len, -fade * 3 * SCALE, flash_len * 2, fade * 6 * SCALE)
        love.graphics.setColor(1, 1, 1, fade * 0.5)
        love.graphics.rectangle("fill", -flash_len, -fade * 5 * SCALE, flash_len * 2, fade * 10 * SCALE)
        love.graphics.setBlendMode("alpha")
        love.graphics.pop()
    end

    love.graphics.setColor(1, 1, 1, 1)
end

function KnightBoxSplitter:onEnd(death)
    super.onEnd(self, death)

    local arena = Game.battle and Game.battle.arena
    if arena then
        arena.visible = true
        if self.split.base_x ~= 0 then
            arena:setPosition(self.split.base_x, self.split.base_y)
            arena:setSize(self.split.base_w, self.split.base_h)
        end
    end

    if self.source_surf then self.source_surf:release(); self.source_surf = nil end
    if self.half_box_a then self.half_box_a:release(); self.half_box_a = nil end
    if self.half_box_b then self.half_box_b:release(); self.half_box_b = nil end

    for _, obj in ipairs(self.tracked_effects) do
        if obj and obj.parent then obj:remove() end
    end
    self.tracked_effects = {}
    self.active_stars = {}
    self.screen_splits = {}

    if self.kris and self.kris.parent then
        self.kris.x = self.original_x
        self.kris.y = self.original_y
        self.kris:setLayer(self.original_layer)
        self.kris:setAnimation("battle/idle")
        self.kris.sprite.flip_x = self.original_flip
        if self.kris.overlay_sprite then
            self.kris.overlay_sprite.flip_x = self.original_overlay_flip
        end
    end

    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(false) end
end

return KnightBoxSplitter
