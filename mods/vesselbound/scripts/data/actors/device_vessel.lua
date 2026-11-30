local actor, super = Class(Actor, "device_vessel")

function actor:init()
    super.init(self)

    self.width = 44
    self.height = 68

    self.path = "enemies/device_enemy"
    self.default = "walk"
    
    self.animations = {
        -- Ключ должен быть "idle", а путь к файлам остаётся "battle/idle"
        ["idle"]      = {"battle/idle", 0.15, true},
        ["check"]     = {"check", 0.30, false},
        ["uncheck"]   = {"check", 0.30, false, frames = {3, 2, 1}},
        ["hurt"]      = {"hurt", 3/30, false},
        ["tired"]     = {"tired", 3/30, false},
        ["spared"]    = {"spared", 3/30, false},
        ["screaming"] = {"screaming", 0.1, true},
    }
end

-- Чтобы в бою при любом сбросе спрайта враг возвращался в "idle", а не в "walk"
function actor:onResetSprite(sprite)
    if Game.battle then
        sprite:setAnimation("idle")
        return true
    end
end

return actor
