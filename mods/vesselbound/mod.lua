function Mod:init()
    Mod.logger = Logger("Vesselbound", ConsoleFormats.GREEN)

    Game:registerEvent("squeak", function(data)
        return Squeak(data.x, data.y, {data.width, data.height, data.polygon})
    end)

    Mod.logger:info("Loaded " .. self.info.name .. "!")
end

function Mod:postUpdate()
    if not Game or not Game.stage then return end

    local is_sealed = Game:getFlag("sealed_kingdom", false)
    local has_fx = Game.stage:getFX("sealed_grayscale")

    if is_sealed and not has_fx then
        Game.stage:addFX(ShaderFX(Assets.getShader("grayscale")), "sealed_grayscale")
    elseif not is_sealed and has_fx then
        Game.stage:removeFX("sealed_grayscale")
    end
end
