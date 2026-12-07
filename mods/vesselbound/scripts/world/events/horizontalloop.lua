---@class HorizontalLoop : Event
local HorizontalLoop, super = Class(Event, "horizontalloop")

local function isGlobalBackgroundObject(obj)
    local id = tostring(obj.id or obj.name or ""):lower()
    if id == "horizontalloop" or obj.is_loop_controller then
        return true
    end
    if id:find("gonerbackground", 1, true) or id:find("churchfog", 1, true) then
        return true
    end
    return false
end

local function cloneColliderWithOffset(src, parent, offset_x)
    if not src then return nil end

    if src.colliders then
        local group_items = {}
        for _, sub in ipairs(src.colliders) do
            local c = cloneColliderWithOffset(sub, parent, offset_x)
            if c then table.insert(group_items, c) end
        end
        return ColliderGroup(parent, group_items)
    end

    if src.width and src.height then
        return Hitbox(parent, (src.x or 0) + offset_x, src.y or 0, src.width, src.height)
    elseif src.points then
        local pts = {}
        for _, pt in ipairs(src.points) do
            table.insert(pts, { pt[1] + offset_x, pt[2] })
        end
        return PolygonCollider(parent, pts)
    elseif src.radius then
        return CircleCollider(parent, (src.x or 0) + offset_x, src.y or 0, src.radius)
    end

    return nil
end

function HorizontalLoop:init(x, y, properties)
    super.init(self, x, y)
    self.properties = properties or {}
    self.visible = false
    self.is_loop_controller = true
end

function HorizontalLoop:unlockCameraX()
    local world = Game.world
    local map = world and world.map
    if not (world and world.camera) then return end

    local map_h = map and ((map.height or 15) * (map.tile_height or 40)) or SCREEN_HEIGHT
    world.width = 9999999
    world.camera.keep_in_bounds = true
    if world.camera.setBounds then
        world.camera:setBounds(-9999999, 0, 19999998, map_h)
    else
        world.camera.bounds = { x = -9999999, y = 0, width = 19999998, height = map_h }
    end
end

function HorizontalLoop:onAdd(parent)
    super.onAdd(self, parent)

    local world = Game.world
    local map = world and world.map
    if not (world and map and map.id) then return end

    if world._loop_spawning_clone then
        self:remove()
        return
    end

    self.orig_map_tiles_w = map.width or 20
    self.chunk_width = self.orig_map_tiles_w * (map.tile_width or 40)
    self.map_id = map.id
    self.current_index = 0

    map.width = 99999
    self:unlockCameraX()

    local base_children = {}
    for _, child in ipairs(world.children) do
        if child ~= world.player and not child:includes(Follower) and not isGlobalBackgroundObject(child) then
            if child:includes(TileLayer) or (ImageLayer and child:includes(ImageLayer)) or child:includes(Event) then
                table.insert(base_children, child)
            end
        end
    end

    self.base_solid = {}
    for _, col in ipairs(map.solid or {}) do
        table.insert(self.base_solid, col)
    end
    self.base_collision = {}
    for _, col in ipairs(map.collision or {}) do
        table.insert(self.base_collision, col)
    end

    self.chunks = {
        [0] = {
            map = map,
            children = base_children,
            added_solids = self.base_solid,
            added_collisions = self.base_collision,
            x = 0
        }
    }

    self:spawnChunk(-1)
    self:spawnChunk(1)
end

function HorizontalLoop:spawnChunk(index)
    if self.chunks[index] then return end

    local world = Game.world
    local active_map = world and world.map
    if not (world and active_map) then return end

    local offset_x = index * self.chunk_width
    local spawned_children = {}

    world._loop_spawning_clone = true
    local orig_addChild = world.addChild

    world.addChild = function(w, child, ...)
        if isGlobalBackgroundObject(child) then
            return child
        end
        if child ~= world.player and not child:includes(Follower) then
            child.x = (child.x or 0) + offset_x
            child._loop_chunk_index = index
            table.insert(spawned_children, child)
        end
        return orig_addChild(w, child, ...)
    end

    local ok, clone_map = pcall(function()
        local m = Registry.createMap(self.map_id, world)
        m:load()
        return m
    end)

    world.addChild = orig_addChild
    world._loop_spawning_clone = false

    if not ok or not clone_map then
        for _, ch in ipairs(spawned_children) do
            if ch and ch.remove then ch:remove() end
        end
        return
    end

    for i = #clone_map.events, 1, -1 do
        local ev = clone_map.events[i]
        if ev and isGlobalBackgroundObject(ev) then
            table.remove(clone_map.events, i)
        end
    end

    active_map.solid = active_map.solid or {}
    active_map.collision = active_map.collision or {}

    local added_solids = {}
    local src_solid = (#(clone_map.solid or {}) > 0) and clone_map.solid or self.base_solid
    for _, src_col in ipairs(src_solid or {}) do
        local cloned = cloneColliderWithOffset(src_col, world, offset_x)
        if cloned then
            table.insert(active_map.solid, cloned)
            table.insert(added_solids, cloned)
        end
    end

    local added_collisions = {}
    local src_col_list = (#(clone_map.collision or {}) > 0) and clone_map.collision or self.base_collision
    for _, src_col in ipairs(src_col_list or {}) do
        local cloned = cloneColliderWithOffset(src_col, world, offset_x)
        if cloned then
            table.insert(active_map.collision, cloned)
            table.insert(added_collisions, cloned)
        end
    end

    self.chunks[index] = {
        map = clone_map,
        children = spawned_children,
        added_solids = added_solids,
        added_collisions = added_collisions,
        x = offset_x
    }
end

function HorizontalLoop:removeChunk(index)
    local chunk = self.chunks[index]
    if chunk then
        local active_map = Game.world and Game.world.map
        if active_map then
            if chunk.added_solids and active_map.solid then
                for _, col in ipairs(chunk.added_solids) do
                    Utils.removeFromTable(active_map.solid, col)
                end
            end
            if chunk.added_collisions and active_map.collision then
                for _, col in ipairs(chunk.added_collisions) do
                    Utils.removeFromTable(active_map.collision, col)
                end
            end
        end

        for _, ch in ipairs(chunk.children or {}) do
            if type(ch) == "table" and ch ~= self and not isGlobalBackgroundObject(ch) and ch.remove then
                ch:remove()
            end
        end

        self.chunks[index] = nil
    end
end

function HorizontalLoop:update()
    super.update(self)

    local world = Game.world
    if not (world and world.player and self.chunk_width) then return end

    if world.camera and world.camera.bounds and world.camera.bounds.width < 1000000 then
        self:unlockCameraX()
    end

    local px = world.player.x
    local new_index = math.floor(px / self.chunk_width)

    if new_index ~= self.current_index then
        local dir = (new_index > self.current_index) and 1 or -1
        self.current_index = new_index

        local old_index = self.current_index - (dir * 2)
        local next_index = self.current_index + dir

        self:removeChunk(old_index)
        self:spawnChunk(next_index)
    end
end

function HorizontalLoop:onRemove(parent)
    super.onRemove(self, parent)

    if Game.world and Game.world.map and self.orig_map_tiles_w then
        Game.world.map.width = self.orig_map_tiles_w
    end

    if self.chunks then
        for idx, chunk in pairs(self.chunks) do
            if idx ~= 0 and chunk and chunk.children then
                for _, ch in ipairs(chunk.children) do
                    if type(ch) == "table" and ch.remove then
                        ch:remove()
                    end
                end
            end
        end
        self.chunks = nil
    end
end

return HorizontalLoop
