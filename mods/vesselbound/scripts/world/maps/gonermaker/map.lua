local GonermakerMap, super = Class(Map)

function GonermakerMap:onEnter()
    super.onEnter(self)

    if Game.world.player then
        Game.world.player.visible = false
    end
    for _, follower in ipairs(Game.world.followers) do
        follower.visible = false
    end
    Game.world.music:stop()

    local term = Console()
    term.auto_start_cutscene = true
    Game.world:addChild(term)
end

return GonermakerMap
