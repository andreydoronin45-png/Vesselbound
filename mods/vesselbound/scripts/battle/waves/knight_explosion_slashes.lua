


local KnightExplosionSlashes, super = Class(Wave)

local WIDTH, HEIGHT = 220, 200
local MOVE_TIME = 0.25
local RETURN_OFFSET = 5
local LEFT_POSITION_OFFSET = 25
local POSE_HOLD = 0.50
local COUNTS = {{2, 3, 4, 5}, {2, 3, 4, 5}, {2, 3, 4, 4}}
local MIN_SEPARATION = 32
local NEAR_DISTANCE = 65
local MIN_ANGLE = math.rad(15)
local WARNING_TIME = 0.90 
local WARNING_FADE_TIME = WARNING_TIME + 0.25
local FINALE_WARNING_TIME = 0.60
local FINALE_STARS = 16
local FINALE_SECOND_WARNING_DELAY = 0.70
local FINALE_ROTATION_OFFSET = math.pi / 8
local SLASH_TIME = 0.75
local EXPLOSION_GROW = 0.50
local EXPLOSION_BURST = 0.20
local RETURN_AFTER_LAST_EXPLOSION = 1.50 
local STARS_PER_SLASH = 13 
local BARRAGE_STARS = {[2] = 13, [3] = 11, [4] = 8, [5] = 6}

function KnightExplosionSlashes:init()
    super.init(self)
    self.tier = math.min(3, math.floor((math.max(1, Game.battle.turn_count) - 1) / 3) + 1)
    self.time = self.tier == 3 and 40.25 or 30
    self.counts = COUNTS[self.tier]
    self:setArenaSize(WIDTH, HEIGHT)
    self.explosion_objects = {}
    self.explosion_stars = {}
end

function KnightExplosionSlashes:onArenaEnter()
    self:setArenaSize(WIDTH, HEIGHT)
end

function KnightExplosionSlashes:track(object)
    if object then self.explosion_objects[#self.explosion_objects + 1] = object end
    return object
end

function KnightExplosionSlashes:setKrisPose(pose)
    local kris = self.kris
    if not kris or not kris.parent then return end
    kris:setSprite(pose)
    local flip = self.original_flip
    if self.kris_on_left then flip = not flip end
    kris.sprite.flip_x = flip
    if kris.overlay_sprite then
        local overlay_flip = self.original_overlay_flip
        if self.kris_on_left then overlay_flip = not overlay_flip end
        kris.overlay_sprite.flip_x = overlay_flip
    end
end

function KnightExplosionSlashes:setKrisVisible(visible)
    local kris = self.kris
    if not kris or not kris.parent then return end
    kris.sprite.visible = visible and self.original_visible or false
    if kris.overlay_sprite then
        kris.overlay_sprite.visible = visible and self.original_overlay_visible or false
    end
end

function KnightExplosionSlashes:chooseSlashPosition(cross)
    local arena = Game.battle and Game.battle.arena
    if not arena then return SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2, 0 end
    local cx, cy = arena:getCenter()
    local soul = Game.battle.soul
    local best_x, best_y, best_angle, best_score
    local period = math.pi / (self.tier == 3 and 3 or (cross and 2 or 1))
    local best_valid = false
    for attempt = 1, 60 do
        local x = cx + love.math.random(-74, 74)
        local y = cy + love.math.random(-36, 36)
        local angle = love.math.random() * period
        local score = 100
        if soul then
            score = math.abs((soul.x - x) * math.cos(angle)
                + (soul.y - y) * math.sin(angle))
            if self.tier == 3 then
                for i = 1, 2 do
                    local a = angle + i * math.pi / 3
                    score = math.min(score, math.abs((soul.x - x) * math.sin(a) - (soul.y - y) * math.cos(a)))
                end
                score = math.min(score, math.abs((soul.x - x) * math.sin(angle) - (soul.y - y) * math.cos(angle)))
            elseif cross then
                score = math.min(score, math.abs(-(soul.x - x) * math.sin(angle)
                    + (soul.y - y) * math.cos(angle)))
            end
        end
        local valid = true
        for _, previous in ipairs(self.barrage_positions) do
            local dx, dy = x - previous.x, y - previous.y
            local separation = math.sqrt(dx * dx + dy * dy)
            local angle_diff = math.abs(angle - previous.angle) % period
            angle_diff = math.min(angle_diff, period - angle_diff)
            if separation < MIN_SEPARATION or (separation < NEAR_DISTANCE and angle_diff < MIN_ANGLE) then
                valid = false
            end
            score = math.min(score, separation * 0.9)
            if separation < NEAR_DISTANCE then
                score = score - math.max(0, MIN_ANGLE - angle_diff) * 30
            end
        end
        if best_score == nil or (valid and not best_valid) or (valid == best_valid and score > best_score) then
            best_x, best_y, best_angle, best_score = x, y, angle, score
            best_valid = valid
        end
        if valid and score >= 48 then break end
    end
    self.barrage_positions[#self.barrage_positions + 1] = {x = best_x, y = best_y, angle = best_angle}
    return best_x, best_y, best_angle
end

function KnightExplosionSlashes:makeSlash(cross, star_count)
    local arena = Game.battle and Game.battle.arena
    if not arena then return end
    local x, y, rotation = self:chooseSlashPosition(cross)
    if self.tier == 3 then
        self:pointedSlash(x, y, rotation, 3, star_count, false)
        return
    end
    self:warnSlash(x, y, rotation, false, cross, star_count)
    if cross then
        self:warnSlash(x, y, rotation + math.pi / 2, true, true, star_count)
    end
end

function KnightExplosionSlashes:pointedSlash(x, y, rotation, blades, stars, finale)
    for i = 0, blades - 1 do
        self:warnSlash(x, y, rotation + i * math.pi / blades, i ~= 0, true, stars, finale)
    end
end

function KnightExplosionSlashes:warnSlash(x, y, rotation, secondary, cross, star_count, grand, manual)
    local arena = Game.battle and Game.battle.arena
    if not arena then return end

    local warning = self:track(Sprite("bullets/explosion_warm_warning", x, y))
    warning:setOrigin(0.5, 0.5)
    warning.layer = BATTLE_LAYERS["above_bullets"]
    warning.rotation = math.rad(60) + (secondary and math.pi / 2 or 0)
    warning:setScale(grand and 5.2 or 4, manual and 0.45 or (grand and 1.05 or 0.8))
    if manual then warning.alpha = 0.55 end
    arena.mask:addChild(warning)
    warning:setScreenPos(x, y)

    self.timer:tween(manual and 1.35 or WARNING_TIME, warning, {rotation = rotation}, "out-quad")
    local function fadeWarning()
        if not warning.parent then return end
        self.timer:tween(manual and (FINALE_WARNING_TIME + 0.25) or WARNING_FADE_TIME, warning, {alpha = 0}, "out-quad")
        self.timer:tween(manual and (FINALE_WARNING_TIME + 0.25) or WARNING_FADE_TIME, warning, {scale_y = 0}, "out-quad", function()
            if warning.parent then warning:remove() end
        end)
    end
    if manual then
        self.timer:after(1.35 - FINALE_WARNING_TIME, fadeWarning)
    else
        fadeWarning()
    end
    if not manual then
        self.timer:after(WARNING_TIME, function()
            self:activateSlash(x, y, rotation, secondary, cross, star_count, grand)
        end)
    end
end

local function drawAdditive(sprite)
    function sprite:draw()
        love.graphics.setBlendMode("add", "alphamultiply")
        Sprite.draw(self)
        love.graphics.setBlendMode("alpha")
    end
end

function KnightExplosionSlashes:spawnEffect(texture, x, y, layer)
    local effect = self:spawnSprite(texture, x, y, layer)
    self:track(effect)
    effect:setOrigin(0.5, 0.5)
    return effect
end

function KnightExplosionSlashes:activateSlash(x, y, rotation, secondary, cross, star_count, grand)
    local arena = Game.battle and Game.battle.arena
    if not arena then return end

    local slash = self:track(self:spawnBulletTo(arena.mask,
        "knight_explosion_slash", x, y))
    slash.rotation = rotation + math.pi / 2
    slash:setOrigin(0.5, 0.5)
    slash:setScale(grand and 4.2 or 3, grand and 2.2 or 1.75)
    slash.layer = BATTLE_LAYERS["bullets"]
    slash:setScreenPos(x, y)
    if cross then
        local axis_x, axis_y = slash:getRelativePos(13.5, 98.5, Game.battle)
        slash:setScreenPos(x + x - axis_x, y + y - axis_y)
    end
    Game.battle:shake(3, 0.1)
    Assets.playSound("knight_slash", 1.25, 0.9)

    local burst_x, burst_y = slash:getRelativePos(13.5, 99, Game.battle)
    if not secondary then
        self:makeExplosion(cross and x or burst_x, cross and y or burst_y, rotation, cross, star_count, grand and 1.35 or nil)
    end
    self.timer:after(0.5, function()
        if slash.parent then
            slash.damage = 0
        end
    end)
    self.timer:after(SLASH_TIME, function()
        if slash.parent then slash:remove() end
    end)
end

function KnightExplosionSlashes:makeExplosion(x, y, rotation, cross, star_count, size_multiplier, instant_burst)
    if not Game.battle then return end

    local cross_scale = (cross and 1.25 or 1) * (size_multiplier or 1)
    local circle = self:spawnEffect("bullets/explosion_ball", x, y)
    circle:setScale(0)
    circle.alpha = 0.4
    circle.color = {1, 0.18, 0.04}
    drawAdditive(circle)

    local core = self:spawnEffect("bullets/explosion_ball", x, y)
    core:setScale(0)
    core.alpha = 1
    core.color = {1, 0.77, 0.54}

    local glow = self:spawnEffect("effects/explosion_hazy_glow", x, y)
    glow:setScale(0)
    glow.alpha = 0.2
    glow.color = {1, 0.23, 0.06}
    drawAdditive(glow)

    local shine = self:spawnEffect("effects/explosion_vfx_shine", x, y)
    shine:setScale(0)
    shine.alpha = 0
    shine.color = {1, 0.47, 0.12}
    drawAdditive(shine)

    if not instant_burst then
        self.timer:tween(EXPLOSION_GROW, shine,
            {alpha = 0.65, scale_x = 1.2, scale_y = 1.2})
        self.timer:tween(0.2, circle,
            {scale_x = 1.2, scale_y = 1.2}, "out-cubic")
        self.timer:tween(0.2, core,
            {scale_x = 0.65, scale_y = 0.65}, "out-cubic")
        self.timer:tween(0.2, glow,
            {scale_x = 0.8, scale_y = 0.8}, "out-cubic")

        if Game.battle.camera then Game.battle.camera:shake(1, 1, 0.2) end
        Assets.playSound("knight_drawpower", 1, 1.5)
        Assets.playSound("knight_star_explosion_close", 1, 1.5)

        for i = 1, 35 do
            self.timer:after(0.01 * i, function()
                if not Game.battle then return end
                local px, py = x + math.random(-65, 65), y + math.random(-65, 65)
                local wind = self:spawnEffect("effects/explosion_wind", px, py)
                wind:setScale(1)
                wind.alpha = 0
                wind.rotation = math.atan2(y - py, x - px)
                self.timer:tween(0.1, wind, {alpha = 1})
                self.timer:tween(0.15, wind,
                    {x = x, y = y, scale_x = 0.1, scale_y = 0.1},
                    "in-cubic", function()
                        if wind.parent then wind:remove() end
                    end)
            end)
        end

        for i = 1, 18 do
            self.timer:after(0.02 * i, function()
                if not Game.battle then return end
                local vortex = self:spawnEffect("effects/explosion_vfx_vortex", x, y)
                vortex:setScale(0.25)
                vortex.alpha = 0
                vortex.rotation = math.rad(math.random(90, 360))
                vortex.color = {1, 0.20, 0.05}
                drawAdditive(vortex)
                self.timer:tween(0.1, vortex, {alpha = 0.25})
                self.timer:tween(0.15, vortex,
                    {x = x, y = y, scale_x = 0.1, scale_y = 0.1,
                     rotation = math.rad(180)}, "in-cubic", function()
                        if vortex.parent then vortex:remove() end
                    end)
            end)
        end

    end

    self.timer:after(instant_burst and 0 or EXPLOSION_GROW, function()
        if not Game.battle then return end
        if shine.parent then shine:remove() end
        Assets.playSound("explosion", 1, 1.1)

        local crack = self:spawnEffect("effects/explosion_vfx_crack", x, y,
            BATTLE_LAYERS["above_bullets"])
        crack:setScale(0.17)
        crack.rotation = math.rad(math.random(-360, 360))
        crack.color = {1, 0.20, 0.06}
        self.timer:after(1.5, function()
            self.timer:tween(1, crack, {color = {0, 0, 0}}, "linear", function()
                if crack.parent then crack:remove() end
            end)
        end)

        local glow2 = self:spawnEffect("effects/explosion_hazy_glow", x, y)
        glow2:setScale(0.8)
        glow2.alpha = 0.3
        glow2.color = {1, 0.31, 0.09}
        drawAdditive(glow2)
        self.timer:tween(2, glow2,
            {scale_x = 1.9, scale_y = 1.9, alpha = 0}, "out-cubic", function()
                if glow2.parent then glow2:remove() end
            end)

        if Game.battle.camera then Game.battle.camera:shake(3.5, 3.5, 0.5) end

        self.timer:tween(0.1, circle,
            {scale_y = 2.25 * cross_scale, scale_x = 2.25 * cross_scale, color = {1, 0.40, 0.10}, alpha = 0.7},
            "out-cubic", function()
                self.timer:tween(0.1, circle,
                    {scale_y = 0, scale_x = 0}, "out-cubic", function()
                        if circle.parent then circle:remove() end
                        self:releaseStars(x, y, cross, star_count)
                    end)
            end)

        self.timer:tween(0.1, glow,
            {scale_y = 1.65 * cross_scale, scale_x = 1.65 * cross_scale, color = {1, 0.31, 0.07}, alpha = 0.6},
            "out-cubic", function()
                self.timer:tween(0.1, glow,
                    {scale_y = 0, scale_x = 0}, "out-cubic", function()
                        if glow.parent then glow:remove() end
                    end)
            end)

        self.timer:tween(0.1, core,
            {scale_y = 1.2 * cross_scale, scale_x = 1.2 * cross_scale}, "out-cubic", function()
                local ring = self:spawnEffect("effects/explosion_hazy_circle", x, y,
                    BATTLE_LAYERS["above_bullets"])
                ring:setScale(0)
                ring.alpha = 0.7
                ring.rotation = math.rad(math.random(-360, 360))
                ring.color = {1, 0.55, 0.20}
                drawAdditive(ring)
                self.timer:tween(1, ring,
                    {scale_x = 1.6, scale_y = 1.6, color = {1, 0.22, 0.05}, alpha = 0},
                    "out-cubic", function()
                        if ring.parent then ring:remove() end
                    end)
                self.timer:tween(0.1, core,
                    {scale_y = 0, scale_x = 0}, "out-cubic", function()
                        if core.parent then core:remove() end
                    end)
            end)

        local wind_count = math.random(3, 4)
        for i = 1, wind_count do
            local wind = self:spawnEffect("effects/explosion_wind", x, y,
                BATTLE_LAYERS["above_bullets"])
            wind:setScale(MathUtils.random(0.9, 1.4))
            wind.alpha = 1
            local direction = rotation + ((i % 2 == 0) and 0 or math.pi)
            direction = direction + math.rad(MathUtils.random(-15, 15))
            wind.physics = {
                speed = MathUtils.random(6, 12),
                direction = direction,
                friction = 0.09
            }
            wind.rotation = direction
            self.timer:tween(MathUtils.random(0.4, 1.2), wind,
                {scale_x = 0, scale_y = 0, alpha = 0}, "out-quad", function()
                    if wind.parent then wind:remove() end
                end)
        end

        local streak = self:spawnEffect("effects/explosion_hazy_glow", x, y,
            BATTLE_LAYERS["above_bullets"])
        streak:setScale(3.1, 0.55)
        streak.alpha = 0.32
        streak.rotation = rotation
        drawAdditive(streak)
        self.timer:tween(0.1, streak,
            {scale_x = 0, scale_y = 0}, "out-quad", function()
                if streak.parent then streak:remove() end
            end)
    end)
end

function KnightExplosionSlashes:releaseStars(x, y, cross, star_count)
    local count = star_count or (cross and 18 or STARS_PER_SLASH)
    local phase = love.math.random() * 2 * math.pi
    for i = 1, count do
        local angle = phase + i * 2 * math.pi / count
        local star = self:spawnBullet("knight_explosion_star", x, y, angle, self.tier >= 2 and 1.8 or 1.5)
        star.layer = BATTLE_LAYERS["bullets"] + 2
        self.explosion_stars[#self.explosion_stars + 1] = star
    end
end


function KnightExplosionSlashes:beginBarrage(index)
    if not self.kris or not self.kris.parent then return end
    self:setKrisVisible(false)
    local count = self.counts[index]
    if not count then return end
    self.barrage_positions = {}
    for i = 1, count do
        local cross = self.tier >= 2
        local star_count = BARRAGE_STARS[count]
        self:makeSlash(cross, star_count)
    end

    local last_explosion = WARNING_TIME + EXPLOSION_GROW + EXPLOSION_BURST
    self.timer:after(last_explosion + RETURN_AFTER_LAST_EXPLOSION, function()
        if index < #self.counts then
            self:crossToNextBarrage(index + 1)
        elseif self.tier == 3 then
            self:finishPointedSlash()
        else
            self:finishWithKris()
        end
    end)
end

function KnightExplosionSlashes:positionKrisForBarrage(number, move_time)
    local kris = self.kris
    local arena = Game.battle and Game.battle.arena
    if not kris or not kris.parent or not arena then return nil end
    local next_from_right = number % 2 == 1
    self.kris_on_left = not next_from_right
    local center_x, center_y = arena:getCenter()
    local target_x = next_from_right and self.original_x
        or (2 * center_x - self.original_x + LEFT_POSITION_OFFSET)
    kris.x = target_x + (self.kris_on_left and RETURN_OFFSET or -RETURN_OFFSET)
    kris.y = (number > #self.counts) and self.original_y or (center_y + 28)
    self:setKrisPose("cyan_reappear")
    self:setKrisVisible(true)
    self.timer:tween(move_time or MOVE_TIME, kris, {x = target_x}, "out-quad")
    return kris
end

function KnightExplosionSlashes:crossToNextBarrage(number)
    if not self:positionKrisForBarrage(number) then return end
    self.timer:after(MOVE_TIME + POSE_HOLD, function()
        self:setKrisPose("cyan_followthrough")
    end)
    self.timer:after(MOVE_TIME + POSE_HOLD + 0.05, function()
        self:setKrisPose("attack_3")
    end)
    self.timer:after(MOVE_TIME + POSE_HOLD + 0.10, function()
        self:setKrisPose("attack_4")
    end)
    self.timer:after(MOVE_TIME + POSE_HOLD + 0.15, function()
        self:beginBarrage(number)
    end)
end

function KnightExplosionSlashes:finishPointedSlash()
    local arena = Game.battle and Game.battle.arena
    if not arena or not self:positionKrisForBarrage(#self.counts + 1) then return end
    self.timer:after(MOVE_TIME + POSE_HOLD, function()
        self:setKrisPose("cyan_followthrough")
    end)
    self.timer:after(MOVE_TIME + POSE_HOLD + 0.10, function()
        self.timer:script(function(wait)
            local attacker = self.kris
            self:setKrisPose("attack_5")
            Assets.playSound("knight_drawpower", 1.5, 0.8)
            Assets.playSound("chargeshot_charge", 1.05, 1.0)
            local sx, sy = attacker.sprite:getRelativePos(59.5, 44, Game.battle)
            local shine = self:track(self:spawnSprite("effects/explosion_vfx_shine", sx, sy, BATTLE_LAYERS["above_bullets"] + 3))
            shine:setOrigin(0.5, 0.5)
            shine:setScale(0.05)
            shine.alpha = 0
            self.timer:tween(1.05, shine, {scale_x = 0.5, scale_y = 0.5, alpha = 0.9}, "out-quad")
            self.timer:tween(1.25, shine, {rotation = math.pi / 2}, "linear")
            local x, y = arena:getCenter()
            for i = 0, 3 do
                self:warnSlash(x, y, i * math.pi / 4, i ~= 0, true, FINALE_STARS, true, true)
            end
            wait(1.05)
            self.timer:tween(0.3, shine, {scale_x = 0.9, scale_y = 0.9, alpha = 0}, "out-quad")
            wait(0.3)
            if shine.parent then shine:remove() end
            self:setKrisPose("attack_6")
            for i = 0, 3 do
                self:activateSlash(x, y, i * math.pi / 4, i ~= 0, true, FINALE_STARS, true)
            end
            for frame = 7, 9 do
                wait(0.083)
                self:setKrisPose("attack_" .. frame)
            end
            wait(0.19)
            self:restoreKris()
            -- Telegraph the second formation after the first slash has nearly cleared.
            wait(FINALE_SECOND_WARNING_DELAY - (3 * 0.083 + 0.19))
            self:pointedSlash(x, y, FINALE_ROTATION_OFFSET, 4, FINALE_STARS, true)
            -- The second formation uses the ordinary 0.90s warning, then explodes.
            -- Allow its stars the same clearance time as the original finale.
            wait(WARNING_TIME + 3)
            self:setFinished()
        end)
    end)
end

function KnightExplosionSlashes:finishWithKris()
    if not self:positionKrisForBarrage(#self.counts + 1) then return end
    self.timer:after(MOVE_TIME + POSE_HOLD, function()
        self:setKrisPose("cyan_followthrough")
    end)

    self.timer:after(MOVE_TIME + POSE_HOLD + 0.52, function()
        self:restoreKris()
    end)
    self.timer:after(MOVE_TIME + POSE_HOLD + 0.67, function()
        self:setFinished()
    end)
end

function KnightExplosionSlashes:restoreKris()
    local kris = self.kris
    if not kris or not kris.parent then return end
    kris.x, kris.y = self.original_x, self.original_y
    self.kris_on_left = false
    kris:setAnimation("battle/idle")
    kris.sprite.flip_x = self.original_flip
    if kris.overlay_sprite then kris.overlay_sprite.flip_x = self.original_overlay_flip end
    self:setKrisVisible(true)
end

function KnightExplosionSlashes:onStart()
    self:setArenaSize(WIDTH, HEIGHT)
    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(true) end
    local kris = self:getAttackers()[1]
    if not kris then return end
    self.kris = kris
    self.original_x, self.original_y = kris.x, kris.y
    self.original_visible = kris.sprite.visible
    self.original_layer = kris.layer
    self.original_flip = kris.sprite.flip_x
    self.original_overlay_visible = kris.overlay_sprite and kris.overlay_sprite.visible
    self.original_overlay_flip = kris.overlay_sprite and kris.overlay_sprite.flip_x
    self.kris_on_left = false
    kris:setLayer(BATTLE_LAYERS["above_bullets"] + 2)
    kris:setAnimation("battle/idle")
    self.timer:after(0.75, function() self:setKrisPose("attack_2") end)
    self.timer:after(0.80, function() self:setKrisPose("attack_3") end)
    self.timer:after(0.85, function() self:setKrisPose("attack_4") end)
    self.timer:after(0.90, function() self:beginBarrage(1) end)
end

function KnightExplosionSlashes:onEnd()
    for _, object in ipairs(self.explosion_objects) do
        if object and object.parent then object:remove() end
    end
    for _, star in ipairs(self.explosion_stars) do
        if star and star.parent then star:remove() end
    end
    self:restoreKris()
    if self.kris and self.kris.parent then
        self.kris:setLayer(self.original_layer)
    end
    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(false) end
end

return KnightExplosionSlashes
