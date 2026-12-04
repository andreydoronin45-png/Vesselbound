local FountainMap, super = Class(Map)

function FountainMap:onEnter()
    super.onEnter(self)

    if not Game:getFlag("barrier_intro_played", false) then
        Game:setFlag("barrier_intro_played", true)
        Game.world:startCutscene("barrier", "intro")
    end
end

return FountainMap
