local VesselCheck, super = Class(Wave)

function VesselCheck:onStart()
    self.time = 8
    self.aim_data = {}
    self.telegraphs = {}

    local attackers = self:getAttackers()
    if #attackers == 0 then return end

    local previous_anims = {}
    for _, attacker in ipairs(attackers) do
        local sprite = attacker:getActiveSprite()
        if sprite then
            previous_anims[attacker] = sprite.anim or "idle"
        end
    end

    local function startAiming()
        local track_duration = 1.5

        for i, attacker in ipairs(attackers) do
            local x, y
            if attacker.getScreenPos then
                x, y = attacker:getScreenPos()
                x = x + attacker.width / 2 - 45
                y = y - 60
            elseif attacker.getAbsolutePos then
                x, y = attacker:getAbsolutePos()
                x = x + attacker.width / 2
                y = y + attacker.height / 2
            else
                x = attacker.x + attacker.width / 2
                y = attacker.y + attacker.height / 2
            end

            table.insert(self.telegraphs, {
                start_x = x,
                start_y = y,
                end_x = Game.battle.soul.x,
                end_y = Game.battle.soul.y,
                life = track_duration,
                tracking = true
            })

            table.insert(self.aim_data, { attacker_index = i, origin_x = x, origin_y = y })
        end

        self.timer:after(track_duration, function()
            for i, data in ipairs(self.aim_data) do
                local tele = self.telegraphs[i]
                if tele then
                    tele.tracking = false
                    tele.life = 0.2
                end

                local soul_x, soul_y = Game.battle.soul.x, Game.battle.soul.y
                local angle = MathUtils.angle(data.origin_x, data.origin_y, soul_x, soul_y)
                
                for j = 1, 5 do
                    self.timer:after((j - 1) * 0.08, function()
                        self:spawnBullet("smallbullet", data.origin_x, data.origin_y, angle, 15)
                    end)
                end
                
                pcall(function() Assets.playSound("snd_spawn_attack") end)
            end

            self.timer:after(1.0, function()
                for _, attacker in ipairs(attackers) do
                    if attacker.setAnimation then
                        attacker:setAnimation("uncheck", function()
                            local prev = previous_anims[attacker]
                            if prev then
                                attacker:setAnimation(prev)
                            else
                                attacker:setAnimation("idle")
                            end
                        end)
                    end
                end
            end)
        end)
    end

    local pending = #attackers
    for _, attacker in ipairs(attackers) do
        if attacker.setAnimation then
            attacker:setAnimation("check", function()
                pending = pending - 1
                if pending <= 0 then startAiming() end
            end)
        else
            pending = pending - 1
            if pending <= 0 then startAiming() end
        end
    end
end

function VesselCheck:update()
    super.update(self)

    for i = #self.telegraphs, 1, -1 do
        local t = self.telegraphs[i]
        
        if t.tracking then
            t.end_x = Game.battle.soul.x
            t.end_y = Game.battle.soul.y
        end

        t.life = t.life - DT
        if t.life <= 0 then
            table.remove(self.telegraphs, i)
        end
    end
end

function VesselCheck:draw()
    super.draw(self)
    if not self.telegraphs then return end

    for _, t in ipairs(self.telegraphs) do
        local alpha = math.min(t.life / 1.5, 1.0) * 0.35
        Draw.setColor(1, 0, 0, alpha)
        love.graphics.setLineWidth(4)
        love.graphics.line(t.start_x, t.start_y, t.end_x, t.end_y)
    end
end

return VesselCheck