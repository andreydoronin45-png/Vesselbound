

local Actor, super = HookSystem.hookScript(Actor)

function Actor:getAnimation(name)
    local animation = super.getAnimation(self, name)
    if self.id == "kris" and name == "battle/idle" and type(animation) == "table" then
        animation = TableUtils.copy(animation)
        animation.frames = {1, 2, 3, 4, 5}
    end
    return animation
end

return Actor
