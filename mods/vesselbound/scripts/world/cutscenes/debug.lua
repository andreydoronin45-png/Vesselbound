return {
    open_console = function(cutscene, event)
        local console = Console()
        console.auto_start_cutscene = false 
        Game.stage:addChild(console)

        cutscene:wait(function()
            return console.parent == nil
        end)

        Game:setBorder("simple")
    end
}
