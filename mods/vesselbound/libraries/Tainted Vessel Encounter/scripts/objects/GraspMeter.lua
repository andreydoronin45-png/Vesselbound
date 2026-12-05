-- "Mash Z to break free" meter shown while a Tainted Vessel hand has hold of your SOUL.
local GraspMeter, super = Class(Object)

function GraspMeter:init(x, y)
    super.init(self, x, y)
    self.layer = BATTLE_LAYERS and BATTLE_LAYERS["above_arena"] or 500
    self.value = 0.45
    self.t = 0
end

function GraspMeter:draw()
    self.t = self.t + DT
    local w, h = 120, 12
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", -w / 2 - 3, -h / 2 - 3, w + 6, h + 6)
    Draw.setColor(1, 1, 1, 1)
    love.graphics.rectangle("line", -w / 2 - 3, -h / 2 - 3, w + 6, h + 6)
    Draw.setColor(0.25, 0.22, 0, 1)
    love.graphics.rectangle("fill", -w / 2, -h / 2, w, h)
    Draw.setColor(1, 0.9, 0.1, 1)
    love.graphics.rectangle("fill", -w / 2, -h / 2, w * MathUtils.clamp(self.value, 0, 1), h)
    local blink = (math.floor(self.t * 6) % 2 == 0)
    Draw.setColor(1, 1, blink and 1 or 0.4, 1)
    love.graphics.setFont(Assets.getFont("main"))
    love.graphics.printf("MASH [Z]!", -80, -h / 2 - 32, 160, "center")
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return GraspMeter
