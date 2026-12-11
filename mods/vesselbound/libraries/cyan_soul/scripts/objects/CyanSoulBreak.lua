local CyanSoulBreak = Class(Object)

local CyanKnifeBurst, burst_super = Class(Object)

function CyanKnifeBurst:init(x, y, count)
    burst_super.init(self, x, y)
    self.layer = BATTLE_LAYERS["above_bullets"] + 1
    self.age = 0
    self.pellets = {}
    self.afterimages = {}
    local rotation = (math.random() - 0.5) * 0.5
    count = count or 3
    for i = 1, count do
        local angle = -math.pi / 2 + (i - (count + 1) / 2) * (2 * math.pi / 3) + rotation
        table.insert(self.pellets, {
            x = 0, y = 0,
            vx = 0, vy = 0,
            dx = math.cos(angle), dy = math.sin(angle),
            delay = (i - 1) * 0.035,
            last_trail = 0,
        })
    end
end

function CyanKnifeBurst:update()
    self.age = self.age + DT
    for i = #self.afterimages, 1, -1 do
        local ghost = self.afterimages[i]
        ghost.age = ghost.age + DT
        if ghost.age >= 0.18 then
            table.remove(self.afterimages, i)
        end
    end
    local bar = Game.battle and Game.battle.tension_bar
    for i = #self.pellets, 1, -1 do
        local pellet = self.pellets[i]
        local old_x, old_y = pellet.x, pellet.y
        local time = self.age - pellet.delay
        if time > 0 and (time < 0.26 or not bar or not bar.parent) then
            local speed = 175 * math.min(time / 0.09, 1)
            pellet.vx = pellet.dx * speed
            pellet.vy = pellet.dy * speed
            pellet.x = pellet.x + pellet.vx * DT
            pellet.y = pellet.y + pellet.vy * DT
        elseif time >= 0.26 and bar and bar.parent then
            local fill_y = math.max(3, math.min(195,
                196 - (Game:getTension() / Game:getMaxTension()) * 196))
            local target_x, target_y = bar:getRelativePos(12, fill_y, self)
            local dx = target_x - pellet.x
            local dy = target_y - pellet.y
            local distance = math.sqrt(dx * dx + dy * dy)
            if distance <= 9 then
                local encounter = Game.battle and Game.battle.encounter
                local reward = 1
                if encounter and encounter.merciless then
                    encounter.knife_reward_tp = (encounter.knife_reward_tp or 0) + 1
                    if encounter.knife_reward_tp > 25 then reward = 0.6 end
                end
                Game:giveTension(reward)
                table.remove(self.pellets, i)
            else
                local flight = time - 0.26
                local speed = math.min(240 + math.min(flight, 0.8) * 900,
                                       distance * 8 + 20)
                local steer = 1 - math.exp(-DT * (4 + math.min(flight, 0.7) * 16))
                pellet.vx = pellet.vx + (dx / distance * speed - pellet.vx) * steer
                pellet.vy = pellet.vy + (dy / distance * speed - pellet.vy) * steer
                pellet.x = pellet.x + pellet.vx * DT
                pellet.y = pellet.y + pellet.vy * DT
            end
        end
        if time > 0.05 and self.age - pellet.last_trail >= 0.035
        and ((pellet.x - old_x)^2 + (pellet.y - old_y)^2) > 1 then
            table.insert(self.afterimages, {x = old_x, y = old_y, age = 0})
            pellet.last_trail = self.age
        end
    end

    if (self.age > 0.35 and #self.pellets == 0 and #self.afterimages == 0) or self.age > 3 then
        self:remove()
        return
    end
    burst_super.update(self)
end

function CyanKnifeBurst:draw()
    for _, ghost in ipairs(self.afterimages) do
        local alpha = 0.48 * (1 - ghost.age / 0.18)
        love.graphics.setColor(0, 1, 1, alpha)
        love.graphics.circle("fill", math.floor(ghost.x + 0.5), math.floor(ghost.y + 0.5), 4)
    end
    for _, pellet in ipairs(self.pellets) do
        local x = math.floor(pellet.x + 0.5)
        local y = math.floor(pellet.y + 0.5)
        love.graphics.setColor(0, 0.25, 0.35, 1)
        love.graphics.circle("fill", x, y, 5)
        love.graphics.setColor(0, 1, 1, 1)
        love.graphics.circle("fill", x, y, 4)
    end
    love.graphics.setColor(1, 1, 1, 1)
    burst_super.draw(self)
end

local function spawnCyanCutEffect(bullet)
    if not Game.battle or not bullet then return end

    local sprite = Sprite("cyan_soul/scampton/break", bullet.x, bullet.y)
    sprite:setOrigin(11 / 36, 12 / 24)
    sprite:setScale(1.5)

    if bullet.physics and bullet.physics.direction then
        sprite.rotation = bullet.physics.direction
    elseif bullet.rotation then
        sprite.rotation = bullet.rotation - (math.pi / 2)
    end

    sprite.layer = BATTLE_LAYERS["above_bullets"]
    sprite:play(0.07, false, function()
        sprite:remove()
    end)
    Game.battle:addChild(sprite)
    local pellet_count = bullet.cyan_tp_pellets
    if pellet_count == nil then pellet_count = 3 end
    if pellet_count > 0 then
        Game.battle:addChild(CyanKnifeBurst(bullet.x, bullet.y, pellet_count))
    end
end

function CyanSoulBreak.spawnReward(bullet, count)
    if Game.battle and count > 0 then
        Game.battle:addChild(CyanKnifeBurst(bullet.x, bullet.y, count))
    end
end

function CyanSoulBreak.destroyBullet(source, bullet)
    if not bullet or not bullet.parent or bullet.cyan_knife_destroyable == false then return end
    if bullet.onCyanClash then
        bullet:onCyanClash(source)
        return
    end
    Kristal.callEvent("onCyanKnifeCutBullet", source, bullet)
    spawnCyanCutEffect(bullet)
    Assets.playSound("bell")
    if bullet.onCyanKnifeCut then
        bullet:onCyanKnifeCut(source)
    else
        bullet:remove()
    end
end

return CyanSoulBreak
