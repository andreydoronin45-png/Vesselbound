local HandFire, super = Class(Wave)

function HandFire:init()
    super.init(self)
    self.time = 10
    self.arena_width = 210
    self.arena_height = 175
end

function HandFire:onStart()
    local arena = Game.battle.arena
    local left = arena:getLeft()
    local right = arena:getRight()
    local top = arena:getTop()
    local bottom = arena:getBottom()

    local enemy = Game.battle and Game.battle:getEnemyBattler("redacted")
    local p = (enemy and enemy.phase) or 1

    local speed_mult
    local repeat_delay
    local stagger_delay

    if p <= 10 then
        speed_mult = 1.0
        repeat_delay = 2.6
        stagger_delay = 0.85
    elseif p <= 25 then
        speed_mult = 1.15
        repeat_delay = 2.3
        stagger_delay = 0.70
    else
        speed_mult = 1.3
        repeat_delay = 2.0
        stagger_delay = 0.55
    end

    self.step = 0

    self.timer:everyInstant(repeat_delay, function()
        self.step = self.step + 1
        local m = speed_mult * MathUtils.random(0.95, 1.05)

        if p <= 10 then
            if self.step % 2 == 1 then
                self:spawnBullet("handbullet", right - 10, bottom - 18, 2, m)
                self:spawnBullet("handbullet", left - 50, top - 42, 1, m)
            else
                self:spawnBullet("handbullet", left - 15, bottom - 10, 4, m)
                self:spawnBullet("handbullet", right - 45, top - 50, 3, m)
            end
        else
            if self.step % 2 == 1 then
                self:spawnBullet("handbullet", right - 10, bottom - 18, 2, m)
                self:spawnBullet("handbullet", left - 50, top - 42, 1, m)

                self.timer:after(stagger_delay, function()
                    if not Game.battle or not Game.battle.arena then return end
                    self:spawnBullet("handbullet", left - 15, bottom - 10, 4, m)
                    self:spawnBullet("handbullet", right - 45, top - 50, 3, m)
                end)
            else
                self:spawnBullet("handbullet", left - 15, bottom - 10, 4, m)
                self:spawnBullet("handbullet", right - 45, top - 50, 3, m)

                self.timer:after(stagger_delay, function()
                    if not Game.battle or not Game.battle.arena then return end
                    self:spawnBullet("handbullet", right - 10, bottom - 18, 2, m)
                    self:spawnBullet("handbullet", left - 50, top - 42, 1, m)
                end)
            end
        end
    end)
end

return HandFire
