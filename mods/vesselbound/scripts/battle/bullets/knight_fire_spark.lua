local KnightFireSpark, super = Class(Bullet)

function KnightFireSpark:init(x, y, dir, speed)
    super.init(self, x, y, "bullets/knight_fire_rain")
    self:setSprite("bullets/knight_fire_rain", 4 / 30, true)
    self:setScale(2)
    self:setOrigin(0.5, 0.5)
    self:setHitbox(5, 5, 6, 8)
    self.physics.direction = dir
    self.physics.speed = speed or 3.7
    self.damage = 55
    self.tp = 0.6
    self.can_graze = true
    self.destroy_on_hit = true
    self.cyan_knife_destroyable = true
    self.cyan_tp_pellets = 1
    self.age = 0

    local flame = self.sprite
    if flame then
        local glow = Sprite("effects/knight_flame_glow/knight_fire_rain_1", -5, -5)
        glow.layer = -1
        glow.alpha = 0.85
        flame.draw_children_below = 0
        flame:addChild(glow)
        function glow:draw()
            local current = flame.frame or 1
            local path = "effects/knight_flame_glow/knight_fire_rain_" .. tostring(current)
            if self.current_glow ~= path then
                self:setSprite(path)
                self.current_glow = path
            end
            local mode, alpha = love.graphics.getBlendMode()
            love.graphics.setBlendMode("add", "alphamultiply")
            Sprite.draw(self)
            love.graphics.setBlendMode(mode, alpha)
        end
    end
end

function KnightFireSpark:update()
    self.age = self.age + DT
    super.update(self)
    if self.age > 2.4 then self:remove() end
end

return KnightFireSpark
