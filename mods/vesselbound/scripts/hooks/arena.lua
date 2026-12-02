local Arena, super = HookSystem.hookScript(Arena)

function Arena:init(x, y, shape)
    super.init(self, x, y, shape)
    if Game.battle and Game.battle.encounter and (Game.battle.encounter.awesomeness or Game.battle.encounter.gray_arena) then
        self.color = {0.44, 0.44, 0.44}
    end
end

return Arena
