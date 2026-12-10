local World, super = HookSystem.hookScript(World)

local function tryKnightmareScene(world)
    if world.knightmare_scene_pending and world.stage and world.map and world.map.id == "grand_fountain"
        and Game.state == "OVERWORLD" and world.state == "GAMEPLAY" and world.player and not Game.battle
        and (not world.cutscene or world.cutscene.ended) then
        world.knightmare_scene_pending = false
        world:startCutscene("knightmare.prebattle")
    end
end

function World:loadMap(...)
    super.loadMap(self, ...)
    self.knightmare_scene_pending = self.map and self.map.id == "grand_fountain"
    -- Normal map transitions load while the screen is fully black. Set up
    -- the cutscene before the transition starts revealing the new map.
    tryKnightmareScene(self)
end

function World:update()
    -- Fallback for direct loads where the world was not staged at loadMap.
    tryKnightmareScene(self)
    super.update(self)
end

return World
