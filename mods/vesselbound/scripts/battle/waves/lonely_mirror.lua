local LonelyMirror, super = Class(Wave)

function LonelyMirror:init()
    super.init(self)
    self.time = 11.5
    self.arena_width = 145
    self.arena_height = 175
    self:setArenaOffset(-135, 0)
end

function LonelyMirror:onStart()
    self.arena = Game.battle.arena
    self.soul = Game.battle.soul
    self.embers = {}

    self.mirror_mode = "point"
    self.axis_flash = 0

    local mirror_x = SCREEN_WIDTH - self.arena.x
    local mirror_y = self.arena.y
    self.mirror_arena = Arena(mirror_x, mirror_y, TableUtils.copy(self.arena.shape, true))
    self.mirror_arena.layer = self.arena.layer
    self.mirror_arena:setColor(0.55, 0.55, 0.65)
    Game.battle:addChild(self.mirror_arena)

    self.mirror_soul = Sprite("player/heart", mirror_x, mirror_y)
    self.mirror_soul:setOrigin(0.5, 0.5)
    self.mirror_soul:setColor(0.55, 0.55, 0.6)
    self.mirror_soul.alpha = 0.7
    self.mirror_soul.layer = (self.soul and self.soul.layer or 500) - 1
    Game.battle:addChild(self.mirror_soul)

    self.timer:after(5.5, function()
        if not self.arena or not self.mirror_arena then return end
        self.mirror_mode = "vertical"
        self.axis_flash = 1.0
        Assets.playSound("alert", 0.5, 0.85)
        Assets.playSound("voice/ralsei", 0.5, 0.3)
    end)

    self.timer:everyInstant(0.52, function()
        if not self.arena or not self.mirror_arena then return end

        local in_left_arena = MathUtils.random() < 0.5
        local target_arena = in_left_arena and self.arena or self.mirror_arena
        local speed = MathUtils.random(2.7, 3.5)

        local spawn_x, spawn_y, dir

        if self.mirror_mode == "vertical" and MathUtils.random() < 0.45 then
            spawn_x = in_left_arena and -15 or (target_arena.width + 15)
            spawn_y = MathUtils.random(18, target_arena.height - 18)
            dir = (in_left_arena and 0 or math.pi) + MathUtils.random(-0.15, 0.15)
        else
            spawn_x = MathUtils.random(16, target_arena.width - 16)
            spawn_y = -15
            dir = math.rad(90) + MathUtils.random(-0.18, 0.18)
        end

        local fire = self:spawnBulletTo(
            target_arena.mask,
            "firebullet",
            spawn_x,
            spawn_y,
            dir,
            speed
        )
        fire:setScale(2.0, 2.0)
        fire.is_catalyst = not in_left_arena
        table.insert(self.embers, fire)
    end)
end

function LonelyMirror:update()
    super.update(self)

    if self.axis_flash > 0 then
        self.axis_flash = math.max(0, self.axis_flash - DT * 2.2)
        if self.mirror_arena then
            local c = 0.55 + (self.axis_flash * 0.45)
            self.mirror_arena:setColor(c, c, math.min(1, c + 0.1))
        end
    end

    if not self.soul or not self.arena or not self.mirror_arena or not self.mirror_soul then return end

    local dx = self.soul.x - self.arena.x
    local dy = self.soul.y - self.arena.y

    self.mirror_soul.x = self.mirror_arena.x - dx
    if self.mirror_mode == "point" then
        self.mirror_soul.y = self.mirror_arena.y - dy
    else
        self.mirror_soul.y = self.mirror_arena.y + dy
    end

    for i = #self.embers, 1, -1 do
        local fire = self.embers[i]
        if fire:isRemoved() then
            table.remove(self.embers, i)
        elseif fire.is_catalyst then
            local fx, fy = fire:getRelativePos(0, 0, Game.battle)
            local dist = MathUtils.dist(self.mirror_soul.x, self.mirror_soul.y, fx, fy)

            -- Точный радиус касания (13px — аналогично коллайдеру настоящей души)
            if dist < 13 then
                fire.is_catalyst = false
                Assets.playSound("break2", 0.55)
                Assets.playSound("voice/ralsei", 0.45, 0.4)

                local base_angle = MathUtils.angle(fx, fy, self.soul.x, self.soul.y)
                for _, spread in ipairs({-0.36, -0.12, 0.12, 0.36}) do
                    self:spawnBullet("shard", fx, fy, base_angle + spread, 6.0)
                end

                fire:remove()
                table.remove(self.embers, i)
            end
        end
    end
end

function LonelyMirror:draw()
    super.draw(self)
    if DEBUG_RENDER and self.mirror_soul then
        love.graphics.setColor(1, 0, 0, 0.8)
        love.graphics.circle("line", self.mirror_soul.x, self.mirror_soul.y, 8)
        love.graphics.setColor(1, 1, 1, 1)
    end
end

function LonelyMirror:onEnd()
    if self.mirror_soul then
        self.mirror_soul:remove()
        self.mirror_soul = nil
    end
    if self.mirror_arena then
        self.mirror_arena:remove()
        self.mirror_arena = nil
    end
    super.onEnd()
end

return LonelyMirror
