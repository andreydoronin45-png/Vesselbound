local KnightFriendling, super = Class(Bullet)

local GRID_COLUMNS, GRID_ROWS = 9, 8
local DIRECTIONS = {
    {angle = 0, frame = 2},
    {angle = -math.pi / 2, frame = 3},
    {angle = math.pi, frame = 4},
    {angle = math.pi / 2, frame = 1},
}

function KnightFriendling:init(x, y, steady, col, row, red, direction)
    super.init(self, x, y, "bullets/knight_friendling/appear")
    self.sprite:play(4 / 30, false)
    self.red_friendling = red or false
    self.cyan_slow_immune = self.red_friendling
    if self.red_friendling then self.color = {1, 0, 0} end
    self.cyan_knife_destroyable = not self.red_friendling
    self.cyan_tp_pellets = 1
    self.destroy_on_hit = false
    self.can_graze = false
    self.tp = 0.25
    self.steady_speed = steady or self.red_friendling
    self.col, self.row = col, row
    self.spawn_direction = direction
    self.age_ticks = 0
    self.friend_active = false
    self.physics.speed = 0
    self:setHitbox(3, 3, 10, 10)
end

function KnightFriendling:getSpeed()
    local speed
    if self.steady_speed then speed = 3.5
    elseif self.age_ticks <= 60 then speed = 5
    elseif self.age_ticks >= 180 then speed = 3
    else speed = 6 - (self.age_ticks - 60) / 120 * 3 end
    return speed * (self.red_friendling and 0.60 or 1)
end

function KnightFriendling:chooseDirection()
    local choices = {}
    if self.col == 0 then
        choices[#choices + 1] = 1
    elseif self.col == GRID_COLUMNS - 1 then
        choices[#choices + 1] = 3
    end
    if self.row == 0 then
        choices[#choices + 1] = 4
    elseif self.row == GRID_ROWS - 1 then
        choices[#choices + 1] = 2
    end
    if #choices == 0 then
        choices = {1, 2, 3, 4}
    end
    local direction = DIRECTIONS[self.spawn_direction or choices[love.math.random(#choices)]]
    self.sprite:setFrame(direction.frame)
    self.physics.direction = direction.angle
    self.physics.speed = self:getSpeed()
end

function KnightFriendling:expire()
    if not self.parent then return end
    if self.wave and Game.battle then
        Assets.playSound("snd_face_hit", 0.75)
        local x, y = self:getScreenPos()
        local laugh = self.wave:spawnSprite("bullets/knight_friendling/laugh", x, y,
            BATTLE_LAYERS["bullets"] + 1)
        if self.masked_to_arena then
            laugh:addFX(MaskFX(function() return Game.battle.arena end))
        end
        if self.red_friendling then laugh.color = {1, 0, 0} end
        laugh:play(1 / 12, false, function(sprite)
            if sprite.parent then sprite:remove() end
        end)
    end
    self:remove()
end

function KnightFriendling:onCyanKnifeCut()
    local battle = Game.battle
    if self.red_friendling and battle then
        local party = battle:getActiveParty()
        if #party > 0 then
            local target = party[love.math.random(#party)]
            local x, y = target:getRelativePos(target.width / 2, target.height / 2, battle)
            local effect = Sprite("effects/attack/slap_r_red", x, y)
            effect:setOrigin(0.5, 0.5)
            effect:setScale(2)
            effect.layer = target.layer + 0.01
            battle:addChild(effect)
            effect:play(1 / 15, false, function(sprite) sprite:remove() end)
            Assets.playSound("damage")
            target.should_darken = false
            target.targeted = true
            local previous = battle.knightmare_red_friendling_hit
            battle.knightmare_red_friendling_hit = true
            battle:hurt(50, true, target)
            battle.knightmare_red_friendling_hit = previous
        end
    end
    if battle and self.wave then
        local x, y = self:getScreenPos()
        local wave = self.wave
        wave.timer:after(22 / 30, function()
            if not wave.ended and Game.battle == battle and love.math.random() < (wave.candy_chance or 0.10) then
                local candy = KnightCandy(x, y)
                battle:addChild(candy)
                wave.candies[#wave.candies + 1] = candy
            end
        end)
    end
    self:expire()
end

function KnightFriendling:onDamage(soul)
    local battle = Game.battle
    if not self.red_friendling or not battle then return super.onDamage(self, soul) end
    local previous = battle.knightmare_red_friendling_hit
    battle.knightmare_red_friendling_hit = true
    local result = super.onDamage(self, soul)
    battle.knightmare_red_friendling_hit = previous
    return result
end

function KnightFriendling:onCollide(soul)
    if self.friend_active then super.onCollide(self, soul) end
end

function KnightFriendling:update()
    self.age_ticks = self.age_ticks + DTMULT
    if self.ambush_x then
        if self.age_ticks >= 65 then self:expire() return end
        if not self.friend_active and self.age_ticks >= 20 then
            self.friend_active = true
            self.cyan_knife_destroyable = true
            self:setSprite("bullets/knight_friendling/idle")
            self:setHitbox(3, 3, 10, 10)
            self.can_graze = true
            local dx, dy = self.ambush_x - self.x, self.ambush_y - self.y
            self.physics.direction = Utils.angle(self.x, self.y, self.ambush_x, self.ambush_y)
            self.sprite:setFrame(math.abs(dx) > math.abs(dy) and (dx > 0 and 2 or 4) or (dy > 0 and 1 or 3))
        end
        if self.friend_active then
            if (self.ambush_x - self.x) * math.cos(self.physics.direction) + (self.ambush_y - self.y) * math.sin(self.physics.direction) <= 5 then
                self:expire()
                return
            end
            self.physics.speed = 3.4
        end
        super.update(self)
        return
    end
    if self.age_ticks >= 300 then self:expire() return end
    if not self.friend_active and self.age_ticks >= 20 then
        self.friend_active = true
        self.cyan_knife_destroyable = true
        self:setSprite("bullets/knight_friendling/idle")
        self:setHitbox(3, 3, 10, 10)
        self.can_graze = true
        self:chooseDirection()
    elseif self.friend_active then
        self.physics.speed = self:getSpeed()
    end

    super.update(self)
end

return KnightFriendling
