local World, super = HookSystem.hookScript(World)

function World:loadMap(...)
    super.loadMap(self, ...)

    if self.map and self.map.id == "grand_fountain"
        and Game.state == "OVERWORLD" and not Game.battle then
        Game:encounter("roaring_knight_kris", true)
    end
end

return World
