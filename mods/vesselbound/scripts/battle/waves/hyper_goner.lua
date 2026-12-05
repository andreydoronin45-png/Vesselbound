local HyperGoner, super = Class(Wave)

function HyperGoner:init()
    super.init(self)
    self.time = 999
    self:setArenaSize(142, 142)
    self.finishing = false
    self.shards = {}

    self.spiral_mode = false
    self.spiral_angle = 0
    self.spiral_burst = 0
end

function HyperGoner:onStart()
    if Game.battle and Game.battle.music then
        Game.battle.music:stop()
        Game.battle.music:play("ch4_credits", 1.8, 1, false)
        Game.battle.music:setVolume(1.8)
    end

    local boss = Game.battle:getEnemyBattler("redacted")
    if Game.battle and Game.battle.arena then
        self.start_arena_x = Game.battle.arena.x
        self.start_arena_y = Game.battle.arena.y
    end

    self.timer:after(0.8, function()
        if boss and boss.sprite then
            local tex = boss.sprite.texture
            if not tex and boss.sprite.frames then
                tex = boss.sprite.frames[boss.sprite.frame or 1]
            end

            local bx, by = boss:getRelativePos(0, 0, Game.battle)
            local sx, sy = boss:getFullScale()

            boss.visible = false

            if tex then
                local fx = FatalEffect(tex, bx, by, function()
                    self:openFullArena()
                end)
                fx:setScale(sx, sy)
                fx.layer = boss.layer
                Game.battle:addChild(fx)
            else
                self:openFullArena()
            end
        else
            self:openFullArena()
        end
    end)
end


function HyperGoner:setupShardBullet(x, y, dir, spd, spin_dir, is_spiral)
    local shard = self:spawnBullet("shard", x, y, dir, spd)
    if shard then
        shard.layer = (BATTLE_LAYERS["above_arena"] or 500) + 1
        shard:setOrigin(0.5, 0.5)
        shard.rotation = dir
        shard.remove_offscreen = false
        shard.destroy_on_hit = false
        shard.inv_frames = 1.0
        shard.spin_dir = spin_dir or 1
        shard.is_spiral = is_spiral or false

        shard.onCollide = function(b, soul)
            local ralsei = Game.battle:getPartyBattler("ralsei")
            if ralsei and ralsei.chara then
                local hp = ralsei.chara:getHealth()
                if hp <= 1 then
                    b.damage = 0
                else
                    b.damage = math.min(15, hp - 1)
                end
            end
            getmetatable(b).__index.onCollide(b, soul)
        end

        table.insert(self.shards, shard)
    end
end

function HyperGoner:spawnShards()
    if self.finishing then return end

    if not self.spiral_mode then
        local side_spawn = MathUtils.random() < 0.75
        local points = {}

        if side_spawn then
            table.insert(points, {x = -20, y = MathUtils.random(10, SCREEN_HEIGHT - 10)})
            table.insert(points, {x = SCREEN_WIDTH + 20, y = MathUtils.random(10, SCREEN_HEIGHT - 10)})
        else
            table.insert(points, {x = MathUtils.random(10, SCREEN_WIDTH - 10), y = -20})
            table.insert(points, {x = MathUtils.random(10, SCREEN_WIDTH - 10), y = SCREEN_HEIGHT + 20})
        end

        for _, pt in ipairs(points) do
            local dir = MathUtils.angle(pt.x, pt.y, 320, 200)
            local spd = MathUtils.random(6.5, 8.5)
            self:setupShardBullet(pt.x, pt.y, dir, spd, 0, false)
        end
    else
        self.spiral_burst = self.spiral_burst + 1
        if self.spiral_burst % 4 == 1 then
            self.spiral_angle = self.spiral_angle + math.rad(22)
            local radius = 380
            for _ = 1, 8 do
                self.spiral_angle = self.spiral_angle + math.rad(45)
                local sx = 320 + math.cos(self.spiral_angle) * radius
                local sy = 200 + math.sin(self.spiral_angle) * radius
                local dir = MathUtils.angle(sx, sy, 320, 200)
                self:setupShardBullet(sx, sy, dir, 9.0, 1, true)
            end
        end
    end
end

function HyperGoner:update()
    super.update(self)

    for i = #self.shards, 1, -1 do
        local s = self.shards[i]
        if not s or s:isRemoved() then
            table.remove(self.shards, i)
        else
            local dist = MathUtils.dist(s.x, s.y, 320, 200)
            if dist <= 16 or self.finishing then
                s:remove()
                table.remove(self.shards, i)
            else
                if s.is_spiral then
                    local dir = MathUtils.angle(s.x, s.y, 320, 200)
                    s.physics.direction = dir + math.rad(34 * s.spin_dir)
                    s.physics.speed = s.physics.speed + 0.18 * DTMULT
                    s.rotation = s.physics.direction
                else
                    s.physics.speed = s.physics.speed + 0.16 * DTMULT
                    s.rotation = s.rotation + 0.15 * DTMULT
                end
            end
        end
    end
end

function HyperGoner:openFullArena()
    if not Game.battle or not Game.battle.arena then return end

    local arena = Game.battle.arena

    if Kristal.hideBorder then
        Kristal.hideBorder(0.6)
    end

    self.timer:tween(0.6, arena, {x = 320, y = 240}, "out-quad")

    local box = {w = arena.width, h = arena.height}
    self.timer:during(0.6, function()
        if not self.finishing then
            arena:setSize(box.w, box.h)
        end
    end)
    self.timer:tween(0.6, box, {w = 656, h = 496}, "out-quad", function()
        if not self.finishing then
            arena:setSize(656, 496)

            self.skull = HyperGonerBody(320, 240, function()
                self:shrinkArenaForUI()
            end)
            self.skull.spawn_callback = function()
                self:spawnShards()
            end
            Game.battle:addChild(self.skull)

            self.timer:after(10.0, function()
                if not self.finishing then
                    self.spiral_mode = true
                end
            end)
        end
    end)

    if Game.battle.soul then
        self.timer:tween(0.6, Game.battle.soul, {x = 320, y = 240}, "out-quad")
    end
end


function HyperGoner:shrinkArenaForUI()
    for _, s in ipairs(self.shards) do
        if s and not s:isRemoved() then
            s:remove()
        end
    end
    self.shards = {}

    if not Game.battle or not Game.battle.arena then
        self:eatBattleUI()
        return
    end

    local arena = Game.battle.arena
    local tx = self.start_arena_x or 320
    local ty = self.start_arena_y or 172

    self.timer:tween(0.5, arena, {x = tx, y = ty}, "in-out-quad")

    local box = {w = arena.width, h = arena.height}
    self.timer:during(0.5, function()
        arena:setSize(box.w, box.h)
    end)

    self.timer:tween(0.5, box, {w = 142, h = 142}, "in-out-quad", function()
        arena:setSize(142, 142)
        self:eatBattleUI()
    end)
end

function HyperGoner:eatBattleUI()
    Game.battle:shakeCamera(5)
    local ui_chunks = UIDebris(320, 200, function()
        self:pullRalseiIn()
    end)
    Game.battle:addChild(ui_chunks)
end

function HyperGoner:pullRalseiIn()
    local ralsei = Game.battle and Game.battle:getPartyBattler("ralsei")
    if not ralsei or not ralsei.sprite then
        self:triggerWhiteout()
        return
    end

    local tex = ralsei.sprite.texture
    if not tex and ralsei.sprite.frames then
        tex = ralsei.sprite.frames[ralsei.sprite.frame or 1]
    end

    if not tex then
        self:triggerWhiteout()
        return
    end

    local rx, ry = ralsei:getScreenPos()
    local sx, sy = ralsei:getFullScale()
    local tw, th = tex:getWidth(), tex:getHeight()

    local start_x = rx - (tw * sx) / 2
    local start_y = ry - (th * sy)

    ralsei.visible = false
    Game.battle:shakeCamera(4)

    local block_size = 6
    if tw >= 100 or th >= 100 then
        block_size = 16
    elseif tw >= 50 or th >= 50 then
        block_size = 8
    end

    local blocks_x = math.ceil(tw / block_size)
    local blocks_y = math.ceil(th / block_size)

    local shred = Object(0, 0)
    shred.layer = 9995
    shred.red_timer = 0
    shred.pieces = {}

    for i = 0, blocks_x do
        for j = 0, blocks_y do
            local qx = i * block_size
            local qy = j * block_size
            local qw = MathUtils.clamp(block_size, 0, tw - qx)
            local qh = MathUtils.clamp(block_size, 0, th - qy)

            if qw > 0 and qh > 0 then
                local quad = love.graphics.newQuad(qx, qy, qw, qh, tw, th)
                local world_x = start_x + (qx + qw / 2) * sx
                local world_y = start_y + (qy + qh / 2) * sy

                table.insert(shred.pieces, {
                    tex = tex,
                    quad = quad,
                    x = world_x,
                    y = world_y,
                    sx = sx,
                    sy = sy,
                    ox = qw / 2,
                    oy = qh / 2,
                    delay = (4 + (j * 3)) - i,
                    kick_speed = 0,
                    suck_vel = 0,
                    angle = 0,
                    spin = MathUtils.random(-0.25, 0.25),
                    size = 1,
                    gone = false
                })
            end
        end
    end

    shred.update = function(obj)
        Object.update(obj)
        obj.red_timer = obj.red_timer + DTMULT

        local left = 0
        for _, b in ipairs(obj.pieces) do
            if not b.gone then
                left = left + 1
                if b.delay > 0 then
                    b.delay = b.delay - DTMULT
                else
                    if b.kick_speed < 6 then
                        b.kick_speed = b.kick_speed + DTMULT
                        b.x = b.x + (b.kick_speed * 0.6) * DTMULT
                    end

                    b.suck_vel = b.suck_vel + 0.5 * DTMULT
                    b.angle = b.angle + b.spin * DTMULT

                    local dir = MathUtils.angle(b.x, b.y, 320, 200) + 0.22
                    b.x = b.x + math.cos(dir) * b.suck_vel * DTMULT
                    b.y = b.y + math.sin(dir) * b.suck_vel * DTMULT

                    local dist = MathUtils.dist(b.x, b.y, 320, 200)
                    if dist < 95 then
                        b.size = MathUtils.clamp(dist / 95, 0.05, 1)
                    end

                    if dist <= 16 then
                        b.gone = true
                    end
                end
            end
        end

        if left == 0 then
            obj:remove()
            self.ralsei_shred = nil
            self:triggerWhiteout()
        end
    end

    shred.draw = function(obj)
        local col = ColorUtils.mergeColor({1, 1, 1}, {1, 0, 0}, MathUtils.clamp(obj.red_timer / 10, 0, 1))
        Draw.setColor(col[1], col[2], col[3], 1)

        for _, b in ipairs(obj.pieces) do
            if not b.gone then
                Draw.draw(
                    b.tex,
                    b.quad,
                    b.x,
                    b.y,
                    b.angle,
                    b.sx * b.size,
                    b.sy * b.size,
                    b.ox,
                    b.oy
                )
            end
        end

        Draw.setColor(1, 1, 1, 1)
        Object.draw(obj)
    end

    Game.battle:addChild(shred)
    self.ralsei_shred = shred
end


function HyperGoner:triggerWhiteout()
    if self.finishing then return end
    self.finishing = true

    if Game.battle and Game.battle.music then
        Game.battle.music:fade(0, 0.5, function()
            if Game.battle and Game.battle.music then
                Game.battle.music:stop()
            end
        end)
    end

    local flash = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    flash:setColor(1, 1, 1, 0)
    flash.layer = 9999
    Game.battle:addChild(flash)

    pcall(function() Assets.playSound("snd_great_shine", 1.0) end)

    self.timer:tween(0.4, flash, {alpha = 1}, "out-quad", function()
        if self.skull then
            self.skull:remove()
        end

        self.timer:tween(0.5, flash, {alpha = 0}, "out-quad", function()
            flash:remove()
            self:setFinished(true)
        end)
    end)
end

function HyperGoner:onEnd()
    if self.skull then
        self.skull:remove()
    end
    if self.ralsei_clone then
        self.ralsei_clone:remove()
    end

    if Kristal.showBorder then
        Kristal.showBorder(0.5)
    end

    if Game.battle then
        if Game.battle.arena then
            Game.battle.arena.visible = true
        end

        if Game.battle.battle_ui then
            Game.battle.battle_ui.visible = true
        end

        if Game.battle.tension_bar then
            Game.battle.tension_bar.visible = true
        end

        if Game.battle.soul then
            Game.battle.soul.visible = true
            Game.battle.soul:setScale(1, 1)
            Game.battle.soul.rotation = 0
        end

        local ralsei = Game.battle:getPartyBattler("ralsei")
        if ralsei then
            ralsei.visible = true
        end

        local boss = Game.battle:getEnemyBattler("redacted")
        if boss then
            boss.visible = true
        end
    end
end

return HyperGoner