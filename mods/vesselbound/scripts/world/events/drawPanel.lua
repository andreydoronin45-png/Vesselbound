local drawOverlay, super = Class(Event, "panel")

function drawOverlay:init(data)
    super.init(self, data.x, data.y, data)

    self:setOrigin(0.5, 0.5)
    self:setScale(2)

    self.after_task = Game.world.timer:every(0.25, function()
        self:spawnAfterimage()
    end)
end

function drawOverlay:onRemove()
    if self.after_task then
        Game.world.timer:cancel(self.after_task)
        self.after_task = nil
    end
end

function drawOverlay:spawnAfterimage()
    local tex = Assets.getTexture("world/dialogue_panel_glow")
    local ai = Sprite(tex, self.x, self.y)
    ai:setOrigin(0.5, 0.5)
    ai:setScale(2)
    ai.alpha = 0
    ai.layer = self.layer + 100
    Game.world:addChild(ai)

    function ai:draw()
        love.graphics.setBlendMode("add", "alphamultiply")
        Sprite.draw(self)
        love.graphics.setBlendMode("alpha")
    end

    local angle = math.random() * math.pi * 2
    Game.world.timer:during(1, function()
        angle = angle + 0.025
        ai.x = self.x + math.cos(angle) * 4
        ai.y = self.y + math.sin(angle) * 4
    end)

    Game.world.timer:tween(1, ai, { alpha = 0.2 }, "in-out-quad", function()
        Game.world.timer:tween(1, ai, { alpha = 0 }, "in-out-quad", function()
            ai:remove()
        end)
    end)
end

function drawOverlay:update()
    super.update(self)
end

function drawOverlay:draw()
    super.draw(self)
    local tex = Assets.getTexture("world/dialogue_panel")
    love.graphics.draw(tex, 0, 0, 0, 1, 1, tex:getWidth() / 2, tex:getHeight() / 2)
end

return drawOverlay
