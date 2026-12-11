local KnightFireSwing, super = Class(Wave)

local RAMP_TIME = 10
local ARENA_WIDTH, ARENA_HEIGHT = 220, 200
local BEGIN_INTERVAL = 0.88
local END_INTERVAL = 0.72
local POSE_STEP = 0.083
local LAST_FRAME_HOLD = 0.19
local POSE_CENTER_Y = {
    idle = 66.5,
    attack_5 = 65,
    attack_6 = 66,
    attack_7 = 66,
    attack_8 = 69,
    attack_9 = 69
}

local function drawAdditive(sprite)
    function sprite:draw()
        local mode, alpha = love.graphics.getBlendMode()
        love.graphics.setBlendMode("add", "alphamultiply")
        Sprite.draw(self)
        love.graphics.setBlendMode(mode, alpha)
    end
end

function KnightFireSwing:init()
    super.init(self)
    self.time = 11
    self.tier = math.min(3, math.floor((math.max(1, Game.battle.turn_count) - 1) / 3) + 1)

    if self.tier == 3 then self.time = 24.75 end
    self:setArenaSize(ARENA_WIDTH, ARENA_HEIGHT)
    self.tracked_effects = {}
end

function KnightFireSwing:onArenaEnter()
    self:setArenaSize(ARENA_WIDTH, ARENA_HEIGHT)
end

function KnightFireSwing:track(object)
    if object then
        self.tracked_effects[#self.tracked_effects + 1] = object
    end
    return object
end

function KnightFireSwing:spawnEffect(texture, x, y, layer)
    local effect = self:spawnSprite(texture, x, y, layer or BATTLE_LAYERS["below_soul"])
    self:track(effect)
    effect:setOrigin(0.5, 0.5)
    return effect
end

function KnightFireSwing:spawnSwingVFX(x, y, dir, scale_mult)
    if not Game.battle then return end
    local sm = scale_mult or 1.0

    local shine = self:spawnEffect("effects/explosion_vfx_shine", x, y, BATTLE_LAYERS["above_bullets"])
    shine:setScale(0.05 * sm)
    shine.alpha = 0
    shine.rotation = dir
    shine.color = {1.0, 0.52, 0.14}
    drawAdditive(shine)
    self.timer:tween(0.07, shine, {scale_x = 0.75 * sm, scale_y = 0.55 * sm, alpha = 0.95}, "out-quad", function()
        if not shine.parent then return end
        self.timer:tween(0.18, shine, {scale_x = 1.15 * sm, scale_y = 0.65 * sm, alpha = 0}, "in-quad", function()
            if shine.parent then shine:remove() end
        end)
    end)

    local glow = self:spawnEffect("effects/explosion_hazy_glow", x, y, BATTLE_LAYERS["above_bullets"] - 1)
    glow:setScale(0.15 * sm)
    glow.alpha = 0
    glow.color = {1.0, 0.30, 0.05}
    drawAdditive(glow)
    self.timer:tween(0.09, glow, {scale_x = 0.65 * sm, scale_y = 0.65 * sm, alpha = 0.58}, "out-quad", function()
        if not glow.parent then return end
        self.timer:tween(0.26, glow, {scale_x = 1.15 * sm, scale_y = 1.15 * sm, alpha = 0}, "in-quad", function()
            if glow.parent then glow:remove() end
        end)
    end)

    local arc = self:spawnEffect("effects/explosion_vfx_shine", x + math.cos(dir) * 22, y + math.sin(dir) * 22, BATTLE_LAYERS["above_bullets"])
    arc.rotation = dir + math.pi / 2
    arc:setScale(0.25 * sm, 0.9 * sm)
    arc.alpha = 0
    arc.color = {1.0, 0.55, 0.16}
    drawAdditive(arc)
    self.timer:tween(0.06, arc, {scale_x = 0.45 * sm, scale_y = 1.65 * sm, alpha = 0.95}, "out-quad", function()
        if not arc.parent then return end
        self.timer:tween(0.16, arc, {scale_x = 0.05, scale_y = 2.1 * sm, alpha = 0}, "in-quad", function()
            if arc.parent then arc:remove() end
        end)
    end)

    local spark_count = math.floor(6 * sm)
    for i = 1, spark_count do
        local spread_ang = dir + math.rad(MathUtils.random(-28, 28))
        local wind = self:spawnEffect("effects/explosion_wind", x, y, BATTLE_LAYERS["above_bullets"])
        local target_scale = MathUtils.random(0.55, 0.95) * sm
        wind:setScale(target_scale * 0.3)
        wind.alpha = 0
        wind.color = {1.0, MathUtils.random(0.35, 0.65), 0.10}
        wind.rotation = spread_ang
        wind.physics = {
            speed = MathUtils.random(7, 14) * sm,
            direction = spread_ang,
            friction = 0.12
        }
        drawAdditive(wind)
        self.timer:tween(0.07, wind, {scale_x = target_scale, scale_y = target_scale, alpha = 0.9}, "out-quad", function()
            if not wind.parent then return end
            self.timer:tween(MathUtils.random(0.18, 0.32), wind, {scale_x = 0, scale_y = 0, alpha = 0}, "in-quad", function()
                if wind.parent then wind:remove() end
            end)
        end)
    end
end

function KnightFireSwing:spawnTeleportVFX(x, y, is_appear)
    if not Game.battle then return end

    local vortex = self:spawnEffect("effects/explosion_vfx_vortex", x, y, BATTLE_LAYERS["above_battlers"] + 1)
    vortex:setScale(is_appear and 0.65 or 0.20)
    vortex.alpha = 0
    vortex.rotation = math.rad(math.random(0, 360))
    vortex.color = {1.0, 0.38, 0.08}
    drawAdditive(vortex)

    local mid_scale = is_appear and 0.40 or 0.50
    local target_scale = is_appear and 0.1 or 0.75
    self.timer:tween(0.08, vortex, {
        scale_x = mid_scale,
        scale_y = mid_scale,
        rotation = vortex.rotation + math.rad(60),
        alpha = 0.75
    }, "out-quad", function()
        if not vortex.parent then return end
        self.timer:tween(0.18, vortex, {
            scale_x = target_scale,
            scale_y = target_scale,
            rotation = vortex.rotation + math.rad(120),
            alpha = 0
        }, "in-cubic", function()
            if vortex.parent then vortex:remove() end
        end)
    end)

    local flash = self:spawnEffect("effects/explosion_vfx_shine", x, y, BATTLE_LAYERS["above_battlers"] + 2)
    flash:setScale(0.1, 0.6)
    flash.alpha = 0
    flash.color = {1.0, 0.55, 0.16}
    drawAdditive(flash)
    self.timer:tween(0.07, flash, {scale_x = 0.45, scale_y = 1.1, alpha = 0.9}, "out-quad", function()
        if not flash.parent then return end
        self.timer:tween(0.16, flash, {scale_x = 0.9, scale_y = 0.15, alpha = 0}, "in-quad", function()
            if flash.parent then flash:remove() end
        end)
    end)
end

function KnightFireSwing:setAttackFrame(attacker, frame)
    if attacker and attacker.parent then
        attacker:setSprite("attack_" .. tostring(frame))
        if self.tier >= 2 and self.original[attacker] then
            for _, sprite in ipairs({attacker.sprite, attacker.overlay_sprite}) do
                local original = self.original[attacker][sprite]
                sprite.flip_x = (self.on_left[attacker] and not original.flip_x) or (not self.on_left[attacker] and original.flip_x)
            end
        end
    end
end

function KnightFireSwing:playSwordAnimation(attacker)
    self.animation_serial = (self.animation_serial or 0) + 1
    local serial = self.animation_serial
    for frame = 5, 9 do
        local f = frame
        self.timer:after((frame - 5) * POSE_STEP, function()
            if serial == self.animation_serial and not self.teleporting[attacker] then self:setAttackFrame(attacker, f) end
        end)
    end
    self.timer:after(4 * POSE_STEP + LAST_FRAME_HOLD, function()
        if attacker and attacker.parent and serial == self.animation_serial and not self.teleporting[attacker] then
            attacker:setAnimation("battle/idle")
            if self.tier >= 2 and self.original[attacker] then
                for _, sprite in ipairs({attacker.sprite, attacker.overlay_sprite}) do
                    local original = self.original[attacker][sprite]
                    sprite.flip_x = (self.on_left[attacker] and not original.flip_x) or (not self.on_left[attacker] and original.flip_x)
                end
            end
        end
    end)
end
function KnightFireSwing:fire(attacker, t)
    self:playSwordAnimation(attacker)
    local x, y = attacker:getRelativePos(attacker.width / 2, attacker.height / 2, Game.battle)
    local dir = self.tier >= 2 and (self.on_left[attacker] and 0 or math.pi)
        or (Game.battle.soul.x < x and math.pi or 0)

    local forward_offset = 48
    x = x + math.cos(dir) * forward_offset
    y = y + math.sin(dir) * forward_offset

    Assets.playSound("laz_c")
    Assets.playSound("knight_slash", 0.75, 1.15)
    if Game.battle.camera then
        Game.battle.camera:shake(1.5, 1.5, 0.12)
    end

    local bullet = self:spawnBullet("knight_fire_sword", x, y, dir, 7.2 + (11.7 - 7.2) * t,
        self.tier >= 2 and 0.24 or 0.28)

    if bullet then
        local target_sx = bullet.scale_x or 1
        local target_sy = bullet.scale_y or 1
        bullet.alpha = 0
        bullet:setScale(target_sx * 0.35, target_sy * 0.25)

        self.timer:tween(0.14, bullet, {
            alpha = 1,
            scale_x = target_sx,
            scale_y = target_sy
        }, "out-quad")
    end
end

function KnightFireSwing:teleport(attacker, wait)
    local state = self.original[attacker]
    local left = self.on_left[attacker]
    self.teleporting[attacker] = true

    local old_x, old_y = attacker:getRelativePos(attacker.width / 2, attacker.height / 2, Game.battle)
    self:spawnTeleportVFX(old_x, old_y, false)

    local sprites = {attacker.sprite, attacker.overlay_sprite}
    for _, sprite in ipairs(sprites) do
        local original = state[sprite]
        local pivot_x = sprite:getScaleOriginExact()
        local offset = sprite:getOffset()
        local center_y = POSE_CENTER_Y[sprite.sprite] or (sprite.texture and sprite.texture:getHeight() / 2 or sprite.height / 2)
        sprite:setScaleOriginExact(pivot_x, offset[2] + center_y)
        self.timer:tween(0.30, sprite, {scale_y = original.scale_y * 0.08}, "in-quad")
    end
    self.timer:tween(0.30, attacker, {x = attacker.x + (left and 18 or -18)}, "in-quad")
    wait(0.30)
    if not attacker.parent then return end
    for _, sprite in ipairs(sprites) do sprite.visible = false end
    wait(0)
    if not attacker.parent then return end
    local cx = Game.battle.arena:getCenter()
    self.on_left[attacker] = not left
    attacker.x = left and state.x or (2 * cx - state.x + 25)
    for _, sprite in ipairs(sprites) do
        local original = state[sprite]
        sprite.scale_y = original.scale_y
        sprite.scale_origin_x = original.scale_origin_x
        sprite.scale_origin_y = original.scale_origin_y
        sprite.scale_origin_exact = original.scale_origin_exact
        sprite.flip_x = (left and original.flip_x) or (not left and not original.flip_x)
        sprite.visible = original.visible
    end

    local new_x, new_y = attacker:getRelativePos(attacker.width / 2, attacker.height / 2, Game.battle)
    self:spawnTeleportVFX(new_x, new_y, true)

    self.teleporting[attacker] = nil
end

function KnightFireSwing:onStart()
    self:setArenaSize(ARENA_WIDTH, ARENA_HEIGHT)
    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(true) end
    self.base_y = {}
    self.original = {}
    self.on_left = {}
    self.teleporting = {}
    for _, attacker in ipairs(self:getAttackers()) do
        self.base_y[attacker] = attacker.y
        local state = {x = attacker.x, layer = attacker.layer}
        attacker:setLayer(math.max(attacker.layer, BATTLE_LAYERS["above_battlers"]))
        for _, sprite in ipairs({attacker.sprite, attacker.overlay_sprite}) do
            state[sprite] = {
                scale_y = sprite.scale_y,
                flip_x = sprite.flip_x,
                visible = sprite.visible,
                scale_origin_x = sprite.scale_origin_x,
                scale_origin_y = sprite.scale_origin_y,
                scale_origin_exact = sprite.scale_origin_exact
            }
        end
        self.original[attacker] = state
        self.on_left[attacker] = false
    end
    self.soul_base_y = soul and soul.y or 0

    self.timer:script(function(wait)
        local elapsed = 0
        local swing = 0
        while elapsed < 10 do
            local t = math.min(elapsed / RAMP_TIME, 1)
            local interval = BEGIN_INTERVAL + (END_INTERVAL - BEGIN_INTERVAL) * t
            swing = swing + 1
            local teleport = self.tier >= 2 and swing % 3 == 0 and elapsed + interval < 10.5
            wait(teleport and interval - 0.30 or interval)
            elapsed = elapsed + interval
            if not Game.battle or not Game.battle.soul then return end
            for _, attacker in ipairs(self:getAttackers()) do
                if teleport then
                    self:teleport(attacker, wait)
                    elapsed = elapsed + DT
                end
                if not attacker.parent then return end
                self:fire(attacker, t)
                if self.tier == 3 and swing % 3 == 1 and elapsed < 9.4 then
                    wait(0.12)
                    self:teleport(attacker, wait)
                    elapsed = elapsed + 0.42 + DT
                    if not attacker.parent then return end
                    self:fire(attacker, t)
                end
            end
        end
        if self.tier == 3 then self:firestorm(wait) end
    end)
end

function KnightFireSwing:releaseStars() end

function KnightFireSwing:clashExplosion(x, y, rotation)
    Registry.getWave("knight_explosion_slashes").makeExplosion(self, x, y, rotation, false, 0, 3, true)
    Assets.playSound("bell")
end
function KnightFireSwing:firestorm(wait)
    self.fixed_height = true
    local attacker = self:getAttackers()[1]
    if not attacker or not attacker.parent then return end
    local cx, cy = Game.battle.arena:getCenter()
    for _, offset in ipairs({-60, 60, -30, 30}) do
        self:teleport(attacker, wait)
        if not attacker.parent then return end
        self.timer:tween(0.20, attacker, {y = self.base_y[attacker] + offset}, "out-quad")
        wait(0.25)
        self:fire(attacker, 0.6)
        wait(0.55)
    end
    wait(0.8)
    self.animation_serial = (self.animation_serial or 0) + 1
    self:setAttackFrame(attacker, 5)
    self.timer:tween(0.25, attacker, {y = self.base_y[attacker]}, "out-quad")
    Assets.playSound("knight_drawpower", 1.5, 0.8)
    Assets.playSound("chargeshot_charge", 1.05, 1.0)

    local sword_x, sword_y = attacker.sprite:getRelativePos(59.5, 44, Game.battle)
    local shine = self:spawnEffect("effects/explosion_vfx_shine", sword_x, sword_y, BATTLE_LAYERS["above_bullets"] + 3)
    local updateShine = shine.update
    function shine:update()
        updateShine(self)
        if attacker.parent and Game.battle then
            local sx, sy = attacker.sprite:getRelativePos(59.5, 44, Game.battle)
            self.x, self.y = sx, sy
        end
    end
    shine:setScale(0.05)
    shine.alpha = 0
    shine.color = {1.0, 0.48, 0.14}
    drawAdditive(shine)
    self.timer:tween(1.05, shine, {scale_x = 0.65, scale_y = 0.65, alpha = 0.95}, "out-quad")
    self.timer:tween(1.25, shine, {rotation = math.pi / 2}, "linear")

    for i = 1, 14 do
        self.timer:after(0.08 * i, function()
            if not attacker.parent or not Game.battle then return end
            local sx, sy = attacker.sprite:getRelativePos(59.5, 44, Game.battle)
            local px, py = sx + math.random(-65, 65), sy + math.random(-65, 65)
            local wind = self:spawnEffect("effects/explosion_wind", px, py, BATTLE_LAYERS["above_bullets"] + 2)
            wind:setScale(0.9)
            wind.alpha = 0
            wind.color = {1.0, 0.42, 0.10}
            wind.rotation = math.atan2(sy - py, sx - px)
            drawAdditive(wind)
            self.timer:tween(0.10, wind, {alpha = 0.9})
            self.timer:tween(0.18, wind, {x = sx, y = sy, scale_x = 0.08, scale_y = 0.08}, "in-cubic", function()
                if wind.parent then wind:remove() end
            end)
        end)
    end

    wait(1.05)
    self.timer:tween(0.3, shine, {scale_x = 1.1, scale_y = 1.1, alpha = 0}, "out-quad")
    wait(0.3)
    if shine.parent then shine:remove() end
    if not attacker.parent then return end

    self:playSwordAnimation(attacker)
    wait(2 * POSE_STEP)
    if not attacker.parent then return end

    local dir = self.on_left[attacker] and 0 or math.pi
    local x = cx + (self.on_left[attacker] and -1 or 1) * (ARENA_WIDTH / 2 + 70)

    if Game.battle.camera then
        Game.battle.camera:shake(4.5, 4.5, 0.45)
    end

    Assets.playSound("scytheburst")
    Assets.playSound("explosion", 0.85, 0.95)
    local giant_bullet = self:spawnBullet("knight_giant_fire_sword", x, cy, dir)
    if giant_bullet then
        local g_sx = giant_bullet.scale_x or 1
        local g_sy = giant_bullet.scale_y or 1
        giant_bullet.alpha = 0
        giant_bullet:setScale(g_sx * 0.4, g_sy * 0.3)
        self.timer:tween(0.22, giant_bullet, {
            alpha = 1,
            scale_x = g_sx,
            scale_y = g_sy
        }, "out-cubic")
    end
    wait(4.0)
    self:setFinished()
end

function KnightFireSwing:update()
    super.update(self)
    if self.fixed_height or not Game.battle or not Game.battle.soul or not self.base_y then return end
    local delta_y = Game.battle.soul.y - self.soul_base_y
    for attacker, base_y in pairs(self.base_y) do
        if attacker.parent then
            local target_y = base_y + delta_y
            attacker.y = attacker.y + (target_y - attacker.y) * math.min(DT * 3, 1)
        end
    end
end

function KnightFireSwing:onEnd(death)
    super.onEnd(self, death)
    for _, eff in ipairs(self.tracked_effects or {}) do
        if eff and eff.parent then
            eff:remove()
        end
    end
    self.tracked_effects = {}

    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(false) end
    if not self.base_y then return end
    for attacker, base_y in pairs(self.base_y) do
        if attacker.parent then
            attacker:setAnimation("battle/idle")
            local state = self.original[attacker]
            if state then
                attacker.x = state.x
                attacker:setLayer(state.layer)
                for _, sprite in ipairs({attacker.sprite, attacker.overlay_sprite}) do
                    local original = state[sprite]
                    sprite.scale_y = original.scale_y
                    sprite.scale_origin_x = original.scale_origin_x
                    sprite.scale_origin_y = original.scale_origin_y
                    sprite.scale_origin_exact = original.scale_origin_exact
                    sprite.flip_x = original.flip_x
                    sprite.visible = original.visible
                end
            end
            Game.battle.timer:tween(0.5, attacker, {y = base_y}, "out-quad")
        end
    end
end

return KnightFireSwing
