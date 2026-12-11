local AshRift, super = Class(Wave)

function AshRift:init()
    super.init(self)
    self.time = 12
    self.arena_width = 185
    self.arena_height = 175
end

function AshRift:onStart()
    self.arena = Game.battle.arena
    self.soul = Game.battle.soul
    self.walls = {}
    self.last_mode = nil

    self.timer:everyInstant(1.25, function()
        if not self.arena then return end

        local modes = {1, 2, 3, 4}
        if self.last_mode then
            table.remove(modes, self.last_mode)
        end
        local mode = TableUtils.pick(modes)
        self.last_mode = mode

        local is_vertical_wall = (mode == 1 or mode == 3)
        local positive_dir = (mode == 1 or mode == 2)

        local speed = 4.5
        local gap_half = 24
        local spacing = 14
        local sway_pad = 24
        local wall_bullets = {}
        local positions = {}

        if is_vertical_wall then
            local start_x = positive_dir and 10 or (self.arena.width - 10)
            local angle = positive_dir and 0 or math.pi
            local gap_y = MathUtils.random(32, self.arena.height - 32)

            for y = -sway_pad, self.arena.height + sway_pad, spacing do
                if math.abs(y - gap_y) > gap_half then
                    local inside = (y >= 0 and y <= self.arena.height)
                    table.insert(positions, {
                        x = start_x,
                        y = y,
                        angle = angle,
                        base = y,
                        inside = inside
                    })
                end
            end
        else
            local start_y = positive_dir and 10 or (self.arena.height - 10)
            local angle = positive_dir and math.rad(90) or math.rad(-90)
            local gap_x = MathUtils.random(32, self.arena.width - 32)

            for x = -sway_pad, self.arena.width + sway_pad, spacing do
                if math.abs(x - gap_x) > gap_half then
                    local inside = (x >= 0 and x <= self.arena.width)
                    table.insert(positions, {
                        x = x,
                        y = start_y,
                        angle = angle,
                        base = x,
                        inside = inside
                    })
                end
            end
        end

        local spawn_delay = 0.018
        local visible_idx = 0
        for _, pos in ipairs(positions) do
            local delay = pos.inside and (visible_idx * spawn_delay) or 0
            if pos.inside then
                visible_idx = visible_idx + 1
            end

            self.timer:after(delay, function()
                if not self.arena then return end
                local fire = self:spawnBulletTo(
                    self.arena.mask,
                    "firebullet",
                    pos.x,
                    pos.y,
                    pos.angle,
                    0
                )
                fire:setScale(1.5, 1.5)
                fire.alpha = pos.inside and 0.35 or 0
                fire.disabled = true
                fire.can_graze = false
                fire.destroy_on_hit = false
                fire.remove_on_hit = false
                fire.remove_offscreen = false
                fire.base_pos = pos.base

                local orig_damage = fire.onDamage
                fire.onDamage = function(b, soul)
                    b.destroy_on_hit = false
                    b.remove_on_hit = false
                    orig_damage(b, soul)
                end

                table.insert(wall_bullets, fire)

                if pos.inside then
                    Assets.playSound("noise", 0.22, 1.15)
                end
            end)
        end

        local total_build_time = (visible_idx * spawn_delay) + 0.15
        self.timer:after(total_build_time, function()
            if not self.arena or #wall_bullets == 0 then return end

            Assets.playSound("alert", 0.5, 0.95)

            for _, fire in ipairs(wall_bullets) do
                if not fire:isRemoved() then
                    fire.alpha = 1
                    fire.disabled = false
                    fire.can_graze = true
                    fire.physics.speed = speed
                end
            end

            table.insert(self.walls, {
                bullets = wall_bullets,
                is_vertical = is_vertical_wall,
                positive = positive_dir,
                siner = MathUtils.random(0, 6)
            })
        end)
    end)
end

function AshRift:update()
    super.update(self)

    for i = #self.walls, 1, -1 do
        local wall = self.walls[i]
        wall.siner = wall.siner + DTMULT * 0.095
        local sway = math.sin(wall.siner) * 16

        local all_gone = true
        for _, fire in ipairs(wall.bullets) do
            if not fire:isRemoved() then
                all_gone = false

                if wall.is_vertical then
                    fire.y = fire.base_pos + sway
                    if (wall.positive and fire.x > self.arena.width + 25) or
                       (not wall.positive and fire.x < -25) then
                        fire:remove()
                    end
                else
                    fire.x = fire.base_pos + sway
                    if (wall.positive and fire.y > self.arena.height + 25) or
                       (not wall.positive and fire.y < -25) then
                        fire:remove()
                    end
                end
            end
        end

        if all_gone then
            table.remove(self.walls, i)
        end
    end
end

return AshRift
