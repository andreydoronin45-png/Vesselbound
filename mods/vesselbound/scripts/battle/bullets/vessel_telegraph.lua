local VesselTelegraph, super = Class(Bullet)

function VesselTelegraph:init(x, y, length, angle, thickness)
    super.init(self, x, y)

    self.length = length or 100
    self.thickness = thickness or 4
    self.rotation = angle or 0

    self.scale_x = 1
    self.scale_y = 1

    self.width = self.length
    self.height = self.thickness

    self.origin_x = 0.5
    self.origin_y = 0.5

    self.damage = 0
    self.remove_on_hit = false

    self.telegraph_color = {1, 0, 0, 0.35}
end

function VesselTelegraph:draw()
    love.graphics.push()

    local draw_x = self.x + self.width / 2
    local draw_y = self.y + self.height / 2

    love.graphics.translate(draw_x, draw_y)
    love.graphics.rotate(self.rotation)

    Draw.setColor(self.telegraph_color)
    
    love.graphics.rectangle(
        "fill",
        -self.length / 2, -self.thickness / 2,
        self.length, self.thickness
    )

    love.graphics.pop()
end

return VesselTelegraph