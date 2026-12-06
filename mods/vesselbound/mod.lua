function Mod:init()
    Mod.logger = Logger("Vesselbound", ConsoleFormats.GREEN)

    Game:registerEvent("squeak", function(data)
        return Squeak(data.x, data.y, {data.width, data.height, data.polygon})
    end)

    Utils.hook(Kristal, "draw", function(orig, ...)
        local barrier = Game and Game.world and Game.world.map and Game.world.map:getEvent("utbarrier3d")
        if barrier and barrier.drawNativeHD then
            local win_w, win_h = love.graphics.getDimensions()
            local scale = math.min(win_w / SCREEN_WIDTH, win_h / SCREEN_HEIGHT)
            if Kristal.getBorder() and BORDER_SCALE then
                scale = BORDER_SCALE
            end
            local ox = (win_w - SCREEN_WIDTH * scale) * 0.5
            local oy = (win_h - SCREEN_HEIGHT * scale) * 0.5
            barrier:drawNativeHD(ox, oy, scale)
        end
        orig(...)
    end)

    Mod.logger:info("Loaded " .. self.info.name .. "!")
end

function Mod:getActionButtons(battler, btn_types)
    if battler and battler.chara and battler.chara.id == "ralsei" then
        if Game.battle and Game.battle.redacted_mercy_locked then
            TableUtils.removeValue(btn_types, "spare")
        end
    end
    return btn_types
end

function Mod:postUpdate()
    if not Game or not Game.stage or not Game.flags then return end

    local is_sealed = Game:getFlag("sealed_kingdom", false)

    if Game.stage:getFX("sealed_grayscale") then
        Game.stage:removeFX("sealed_grayscale")
    end

    if Game.world then
        local has_world_fx = Game.world:getFX("sealed_world_gray")
        if is_sealed and not has_world_fx then
            Game.world:addFX(ShaderFX(Assets.getShader("grayscale")), "sealed_world_gray")
        elseif not is_sealed and has_world_fx then
            Game.world:removeFX("sealed_world_gray")
        end

        if Game.world.menu then
            local has_menu_fx = Game.world.menu:getFX("sealed_ui_red")
            if is_sealed and not has_menu_fx then
                Game.world.menu:addFX(ShaderFX(Assets.getShader("grayscalered")), "sealed_ui_red")
            elseif not is_sealed and has_menu_fx then
                Game.world.menu:removeFX("sealed_ui_red")
            end
        end
    end

    if Game.battle and Game.battle.battle_ui then
        local has_battle_ui_fx = Game.battle.battle_ui:getFX("sealed_battle_ui_red")
        if is_sealed and not has_battle_ui_fx then
            Game.battle.battle_ui:addFX(ShaderFX(Assets.getShader("grayscalered")), "sealed_battle_ui_red")
        elseif not is_sealed and has_battle_ui_fx then
            Game.battle.battle_ui:removeFX("sealed_battle_ui_red")
        end
    end
end
