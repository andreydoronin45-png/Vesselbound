local Arena, super = HookSystem.hookScript(Arena)

function Arena:init(x, y, shape)
    super.init(self,x, y, shape)
    if Game.battle.encounter.awesomeness then
        self.color = {0.44, 0.44, 0.44}
    end
end

return Arena