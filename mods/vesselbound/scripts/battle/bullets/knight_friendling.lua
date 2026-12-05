local KnightFriendling, super = Class(Bullet)

local TILE = 32
local GRID_COLUMNS, GRID_ROWS = 9, 8
local DIRECTIONS = {
    {col = 1, row = 0, angle = 0, frame = 2},
    {col = 0, row = -1, angle = -math.pi / 2, frame = 3},
    {col = -1, row = 0, angle = math.pi, frame = 4},
    {col = 0, row = 1, angle = math.pi / 2, frame = 1},
}

function KnightFriendling:init(x, y, chase, col, row, red)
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
    self.mode = chase and "path" or "wander"
    self.col, self.row = col, row
    self.age_ticks = 0
    self.step_progress = 0
    self.direction_index = nil
    self.friend_active = false
    self.physics.speed = 0
    self:setHitbox(3, 3, 10, 10)
end

function KnightFriendling:getSpeed()
    if self.red_friendling then return (self.mode == "path" and 3.5 or 3) * 0.60 end
    local speed
    if self.mode == "path" then speed = 3.5
    elseif self.age_ticks <= 60 then speed = 5
    elseif self.age_ticks >= 180 then speed = 3
    else speed = 6 - (self.age_ticks - 60) / 120 * 3 end
    return speed * (self.red_friendling and 0.60 or 1)
end

function KnightFriendling:chooseDirection()
    local wave = self.wave
    if not wave then return end
    local choices = {}
    for index, direction in ipairs(DIRECTIONS) do
        if wave:friendCellInBounds(self.col + direction.col, self.row + direction.row) then
            choices[#choices + 1] = index
        end
    end
    if #choices == 0 then
        self.physics.speed = 0
        return
    end

    local chosen
    local soul = Game.battle and Game.battle.soul
    if self.mode == "path" and soul then
        local target_col = Utils.clamp(math.floor((soul.x - wave.grid_x) / TILE + 0.5),
            0, GRID_COLUMNS - 1)
        local target_row = Utils.clamp(math.floor((soul.y - wave.grid_y) / TILE + 0.5),
            0, GRID_ROWS - 1)
        local nearest
        for _, index in ipairs(choices) do
            local direction = DIRECTIONS[index]
            local distance = math.abs(target_col - self.col - direction.col)
                + math.abs(target_row - self.row - direction.row)
            if not nearest or distance < nearest then
                nearest = distance
                chosen = index
            end
        end
    else
        chosen = love.math.random(4)
        for _ = 1, 4 do
            local direction = DIRECTIONS[chosen]
            if wave:friendCellInBounds(self.col + direction.col, self.row + direction.row) then
                break
            end
            chosen = chosen % 4 + 1
        end
    end
    self.direction_index = chosen
    local direction = DIRECTIONS[chosen]
    self.sprite:setFrame(direction.frame)
    self.physics.direction = direction.angle
    self.physics.speed = self:getSpeed()
    self.step_progress = 0
end

function KnightFriendling:expire()
    if not self.parent then return end
    if self.wave and Game.battle then
        Assets.playSound("snd_face_hit", 0.75)
        local laugh = self.wave:spawnSprite("bullets/knight_friendling/laugh", self.x, self.y,
            BATTLE_LAYERS["bullets"] + 1)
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
            battle:hurt(50, true, target)
        end
    end
    if battle and self.wave then
        local x, y = self.x, self.y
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
        if self.formation_spawn then
            self.formation_spawn = nil
            self.grid_offset_x = self.x - (self.wave.grid_x + self.col * TILE)
            self.grid_offset_y = self.y - (self.wave.grid_y + self.row * TILE)
        end
        self:chooseDirection()
    elseif self.friend_active then
        self.physics.speed = self:getSpeed()
    end

    local previous_x, previous_y = self.x, self.y
    super.update(self)
    if not self.friend_active or not self.parent or not self.direction_index then return end
    self.step_progress = self.step_progress + Utils.dist(self.x, self.y, previous_x, previous_y)
    if self.step_progress >= (self.mode == "path" and 31.5 or 32) then
        local direction = DIRECTIONS[self.direction_index]
        self.col = self.col + direction.col
        self.row = self.row + direction.row
        self.x = self.wave.grid_x + self.col * TILE + (self.grid_offset_x or 0)
        self.y = self.wave.grid_y + self.row * TILE + (self.grid_offset_y or 0)
        if self.mode == "wander" and not self.wave:hasChasingFriend(self) then
            self.mode = "path"
        end
        self:chooseDirection()
    end
end

return KnightFriendling
