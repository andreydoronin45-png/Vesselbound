local KnightFriendlingDive, super = Class(Wave)

local TILE = 32
local WIDTH, HEIGHT = 330, 300
local FRIEND_INTERVAL = 0.25
local GRID_COLUMNS, GRID_ROWS = 9, 8
local STRIKE_HALF_WIDTH = 55

function KnightFriendlingDive:init()
    super.init(self)
    self.time = 14
    self.tier = math.min(3, math.floor((math.max(1, Game.battle.turn_count) - 1) / 3) + 1)
    self.friend_interval = self.tier == 2 and 0.2 or (self.tier == 3 and 0.4 or FRIEND_INTERVAL)
    self.candy_chance = self.tier >= 2 and 0.05 or 0.10
    self:setArenaSize(WIDTH, HEIGHT)
    self.friendlings = {}
    self.candies = {}
    self.ended = false
    self.elapsed = 0
    self.next_strike = self.tier == 1 and 0.85 or (self.tier == 2 and 0.75 or 0.68)
    self.strike_interval = self.tier == 1 and 3.0 or (self.tier == 2 and 1.95 or 1.65)
    self.next_ambush = self.tier == 3 and 2.1 or nil
    self.ambush_interval = 4.0
    self.total_spawned = 0
    self.red_spawned = 0
    self.red_ratio = self.tier == 2 and 0.20 or (self.tier == 3 and 0.15 or 0)
    self.red_phase = self.tier >= 2 and love.math.random() or 0
end

function KnightFriendlingDive:onArenaEnter()
    self:setArenaSize(WIDTH, HEIGHT)
end

function KnightFriendlingDive:friendCellInBounds(col, row)
    return col >= 0 and col < GRID_COLUMNS and row >= 0 and row < GRID_ROWS
end

function KnightFriendlingDive:spawnFriendlingAtCell(col, row, steady, red, direction)
    local arena = Game.battle and Game.battle.arena
    if not arena then return nil end
    local cx, cy = arena:getCenter()
    self.grid_x = cx - (GRID_COLUMNS - 1) * 16
    self.grid_y = cy - (GRID_ROWS - 1) * 16
    if not self:friendCellInBounds(col, row) then return nil end
    local x, y = self.grid_x + col * 32, self.grid_y + row * 32
    local friend = self:spawnBullet("knight_friendling",
        x, y, steady, col, row, red, direction)
    friend:addFX(MaskFX(function() return Game.battle.arena end))
    friend.remove_offscreen = false
    friend.masked_to_arena = true
    self.friendlings[#self.friendlings + 1] = friend
    self.total_spawned = self.total_spawned + 1
    if red then self.red_spawned = self.red_spawned + 1 end
    return friend
end

function KnightFriendlingDive:spawnPentagonAmbush()
    local battle = Game.battle
    local soul = battle and battle.soul
    if not soul or not battle.arena then return end
    local cx, cy = battle.arena:getCenter()
    self.grid_x = cx - (GRID_COLUMNS - 1) * 16
    self.grid_y = cy - (GRID_ROWS - 1) * 16
    local radius = 68
    local center_x = Utils.clamp(soul.x, cx - WIDTH / 2 + radius + 10, cx + WIDTH / 2 - radius - 10)
    local center_y = Utils.clamp(soul.y, cy - HEIGHT / 2 + radius + 10, cy + HEIGHT / 2 - radius - 10)
    local phase = love.math.random() * math.pi * 2
    local red_slot = love.math.random(5)
    for i = 1, 5 do
        local angle = phase + (i - 1) * math.pi * 2 / 5
        local x = center_x + math.cos(angle) * radius
        local y = center_y + math.sin(angle) * radius
        local col = Utils.clamp(math.floor((x - self.grid_x) / TILE + 0.5), 0, GRID_COLUMNS - 1)
        local row = Utils.clamp(math.floor((y - self.grid_y) / TILE + 0.5), 0, GRID_ROWS - 1)
        local friend = self:spawnBullet("knight_friendling", x, y, true, col, row, i == red_slot)
        friend.ambush_x = center_x
        friend.ambush_y = center_y
        friend.cyan_slow_immune = false
        self.friendlings[#self.friendlings + 1] = friend
        self.total_spawned = self.total_spawned + 1
        if i == red_slot then self.red_spawned = self.red_spawned + 1 end
    end
end

function KnightFriendlingDive:spawnFriendling()
    local arena = Game.battle and Game.battle.arena
    local soul = Game.battle and Game.battle.soul
    if not arena or not soul then return end
    local cx, cy = arena:getCenter()
    self.grid_x = cx - (GRID_COLUMNS - 1) * 16
    self.grid_y = cy - (GRID_ROWS - 1) * 16
    local edge_candidates = {}
    local inner_candidates = {}
    for col = 0, GRID_COLUMNS - 1 do
        for row = 0, GRID_ROWS - 1 do
            local x = self.grid_x + col * 32
            local y = self.grid_y + row * 32
            local spaced = (x - soul.x)^2 + (y - soul.y)^2 >= 30^2
            for _, other in ipairs(self.friendlings) do
                if other.parent then
                    local other_x, other_y = other:getScreenPos()
                    if (x - other_x)^2 + (y - other_y)^2 < 15^2 then
                        spaced = false
                        break
                    end
                end
            end
            if spaced then
                local directions = {}
                if col == 0 then
                    directions[#directions + 1] = 1
                elseif col == GRID_COLUMNS - 1 then
                    directions[#directions + 1] = 3
                end
                if row == 0 then
                    directions[#directions + 1] = 4
                elseif row == GRID_ROWS - 1 then
                    directions[#directions + 1] = 2
                end
                if #directions == 0 then directions = {1, 2, 3, 4} end
                for i = #directions, 1, -1 do
                    if directions[i] == self.last_regular_direction then
                        table.remove(directions, i)
                    end
                end
                if #directions > 0 then
                    local edge = col == 0 or col == GRID_COLUMNS - 1
                        or row == 0 or row == GRID_ROWS - 1
                    local candidates = edge and edge_candidates or inner_candidates
                    candidates[#candidates + 1] = {col = col, row = row, directions = directions}
                end
            end
        end
    end
    local candidates = #edge_candidates > 0 and edge_candidates or inner_candidates
    if #candidates == 0 then return end
    local position = candidates[love.math.random(#candidates)]
    local col, row = position.col, position.row
    local direction = position.directions[love.math.random(#position.directions)]
    local index = #self.friendlings + 1
    local steady = index % 5 == 2 or index % 5 == 0
    local target = math.floor((self.total_spawned + 1) * self.red_ratio + self.red_phase)
    local red = self.tier >= 2 and self.red_spawned < target
    local friend = self:spawnFriendlingAtCell(col, row, steady, red, direction)
    if friend then self.last_regular_direction = direction end
end

function KnightFriendlingDive:spawnTeleport(x, y)
    if not Game.battle then return end
    local teleport = self:spawnSprite("effects/knightmare_teleport", x, y,
        BATTLE_LAYERS["above_bullets"] + 1)
    teleport:setScale(2)
    teleport:play(0.055, false, function(sprite)
        if sprite.parent then sprite:remove() end
    end)
    function teleport:draw()
        local old_shader = love.graphics.getShader()
        love.graphics.setShader(Assets.getShader("knightmare_teleport"))
        Sprite.draw(self)
        love.graphics.setShader(old_shader)
    end
    return teleport
end

function KnightFriendlingDive:chooseStrikeX()
    local arena = Game.battle.arena
    local cx = arena:getCenter()
    local options = {}
    for _, friend in ipairs(self.friendlings) do
        if friend.parent and friend.friend_active then
            local friend_x = friend:getScreenPos()
            options[#options + 1] = friend_x
        end
    end
    if #options > 0 then
        return Utils.clamp(options[love.math.random(#options)],
            cx - arena.width / 2 + STRIKE_HALF_WIDTH,
            cx + arena.width / 2 - STRIKE_HALF_WIDTH)
    end
    return cx + love.math.random(-math.floor(arena.width / 2) + STRIKE_HALF_WIDTH,
        math.floor(arena.width / 2) - STRIKE_HALF_WIDTH)
end

function KnightFriendlingDive:beginWarning()
    if not Game.battle or not Game.battle.arena then return end
    local arena = Game.battle.arena
    local _, cy = arena:getCenter()
    local x = self:chooseStrikeX()
    if self.kris and self.kris.parent then
        self.kris.sprite.visible = false
        if self.kris.overlay_sprite then self.kris.overlay_sprite.visible = false end
    end

    self:spawnTeleport(x, cy - arena.height / 2 - 24)
    local top = cy - arena.height / 2
    self.dive = self:spawnBullet("knight_fountain_dive", x, top + 52, arena.height)
end

function KnightFriendlingDive:showDiveWarning(x)
    if not Game.battle or not Game.battle.arena then return end
    local arena = Game.battle.arena
    local _, cy = arena:getCenter()
    local warning = self:spawnSpriteTo(arena.mask,
        "bullets/explosion_warm_warning", x, cy,
        BATTLE_LAYERS["above_bullets"])
    self.warning = warning
    warning:setScreenPos(x, cy)
    warning.rotation = math.pi / 2
    warning:setScale((arena.height + 40) / 142, (arena.width / 3 + 24) / 18)
    warning.alpha = 0.55
end

function KnightFriendlingDive:clearDiveWarning()
    if self.warning and self.warning.parent then self.warning:remove() end
    self.warning = nil
end

function KnightFriendlingDive:onStart()
    self:setArenaSize(WIDTH, HEIGHT)
    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(true) end
    self.kris = self:getAttackers()[1]
    if self.kris then
        self.original_visible = self.kris.sprite.visible
        self.original_overlay_visible = self.kris.overlay_sprite
            and self.kris.overlay_sprite.visible
    end
    self.timer:after(0.1, function()
        if Game.battle then self:spawnFriendling() end
        self.timer:every(self.friend_interval, function()
            if Game.battle then self:spawnFriendling() end
        end)
    end)
end

function KnightFriendlingDive:update()
    super.update(self)
    self.elapsed = self.elapsed + DT
    if self.dive and not self.dive.parent then self.dive = nil end
    if self.next_ambush and self.elapsed >= self.next_ambush and self.elapsed < self.time - 3 then
        self:spawnPentagonAmbush()
        self.next_ambush = self.next_ambush + self.ambush_interval
    end
    if self.elapsed >= self.next_strike and self.elapsed < self.time - 2 and not self.dive then
        self:beginWarning()
        self.next_strike = self.next_strike + self.strike_interval
    end
end

function KnightFriendlingDive:onEnd()
    self.ended = true
    self:clearDiveWarning()
    for _, candy in ipairs(self.candies) do
        if candy.parent then candy:remove() end
    end
    for _, object in ipairs(self.objects) do
        if object.parent then object:remove() end
    end
    if self.kris and self.kris.parent then
        self.kris.sprite.visible = self.original_visible
        if self.kris.overlay_sprite then
            self.kris.overlay_sprite.visible = self.original_overlay_visible
        end
    end
    local soul = Game.battle and Game.battle.soul
    if soul and soul.setCyanActive then soul:setCyanActive(false) end
end

return KnightFriendlingDive
