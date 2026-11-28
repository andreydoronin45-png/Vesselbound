function Mod:init()

    Mod.logger = Logger("Vesselbound", ConsoleFormats.GREEN)


    Game:registerEvent("squeak", function(data)
        return Squeak(data.x, data.y, {data.width, data.height, data.polygon})
    end)

    Mod.logger:info("Loaded " .. self.info.name .. "!")
end
