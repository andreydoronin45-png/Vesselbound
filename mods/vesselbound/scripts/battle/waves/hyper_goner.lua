local HyperGoner, super = Class(Wave)

function HyperGoner:init()
    super.init(self)
    self.time = 999
    self:setArenaSize(142, 142)
    self.finishing = false
    self.shards = {}
end

function HyperGoner:onStart()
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

function HyperGoner:spawnShards()
    if self.finishing then return end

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
        local spd = MathUtils.random(4.5, 6.5)
        local shard = self:spawnBullet("shard", pt.x, pt.y, dir, spd)
        if shard then
            shard.layer = (BATTLE_LAYERS["above_arena"] or 500) + 1
            shard.rotation = dir
            shard.remove_offscreen = false
            shard.destroy_on_hit = false
            shard.inv_frames = 1.0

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
end

function HyperGoner:update()
    super.update(self)

    for i = #self.shards, 1, -1 do
        local s = self.shards[i]
        if not s or s:isRemoved() then
            table.remove(self.shards, i)
        else
            local dist = MathUtils.dist(s.x, s.y, 320, 200)
            if dist <= 22 or self.finishing then
                s:remove()
                table.remove(self.shards, i)
            else
                s.physics.speed = s.physics.speed + 0.12 * DTMULT
                s.rotation = s.rotation + 0.15 * DTMULT
            end
        end
    end
end

function HyperGoner:openFullArena()
    if not Game.battle or not Game.battle.arena then return end

    local arena = Game.battle.arena

    if Game.battle.music then
        Game.battle.music:fade(0, 0.5, function()
            if not self.finishing and Game.battle and Game.battle.music then
                Game.battle.music:play("dont_forget_epic", 1.8, 1, false)
                Game.battle.music:setVolume(3)
            end
        end)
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

    local center_y = ry - (tex:getHeight() * sy) / 2

    ralsei.visible = false

    local clone = Sprite(tex, rx, center_y)
    clone:setOrigin(0.5, 0.5)
    clone:setScale(sx, sy)
    clone.layer = 9995
    Game.battle:addChild(clone)
    self.ralsei_clone = clone

    self.timer:tween(2.4, clone, {
        x = 320,
        y = 200,
        scale_x = 0.05,
        scale_y = 0.05,
        rotation = math.rad(160),
        alpha = 0
    }, "in-quad", function()
        clone:remove()
        self.ralsei_clone = nil
        self:triggerWhiteout()
    end)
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
    end
    local boss = Game.battle:getEnemyBattler("redacted")
    if boss then
        boss.visible = true
    end
end

return HyperGoner
