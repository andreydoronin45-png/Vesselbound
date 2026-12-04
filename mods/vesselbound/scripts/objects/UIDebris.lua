local UIDebris, super = Class(Object, "UIDebris")

function UIDebris:init(mouth_x, mouth_y, on_done)
    super.init(self, 0, 0)
    self.layer = 9990
    self.mouth_x = mouth_x or 320
    self.mouth_y = mouth_y or 200
    self.on_done = on_done

    self.chunks = {}
    self.captured = false

    local ui = Game.battle and Game.battle.battle_ui
    local arena = Game.battle and Game.battle.arena
    local tp_bar = Game.battle and Game.battle.tension_bar

    if not ui and not arena and not tp_bar then
        if self.on_done then self.on_done() end
        self:remove()
        return
    end

    local ui_canvas = love.graphics.newCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)
    love.graphics.push("all")
    love.graphics.setCanvas(ui_canvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.origin()

    if arena and arena.visible then arena:fullDraw() end
    if tp_bar and tp_bar.visible then tp_bar:fullDraw() end
    if ui and ui.visible then ui:fullDraw() end

    love.graphics.pop()

    if arena then arena.visible = false end
    if tp_bar then tp_bar.visible = false end
    if ui then ui.visible = false end

    local raw_ui = ui_canvas:newImageData()
    local step = 16
    for px = 0, SCREEN_WIDTH - step, step do
        for py = 30, SCREEN_HEIGHT - step, step do
            local has_pixels = false
            for sx = px, px + step - 1, 4 do
                for sy = py, py + step - 1, 4 do
                    local _, _, _, a = raw_ui:getPixel(sx, sy)
                    if a > 0.05 then
                        has_pixels = true
                        break
                    end
                end
                if has_pixels then break end
            end

            if has_pixels then
                local quad = love.graphics.newQuad(px, py, step, step, SCREEN_WIDTH, SCREEN_HEIGHT)
                local mid_x = px + step / 2
                local mid_y = py + step / 2
                local dist_to_mouth = MathUtils.dist(mid_x, mid_y, self.mouth_x, self.mouth_y)
                local wait = (dist_to_mouth / 460) * 1.4 + MathUtils.random(0, 0.4)

                table.insert(self.chunks, {
                    snap = ui_canvas,
                    quad = quad,
                    x = mid_x,
                    y = mid_y,
                    ox = step / 2,
                    oy = step / 2,
                    angle = 0,
                    spin = MathUtils.random(-0.28, 0.28),
                    vel = 0,
                    wait = wait,
                    size = 1,
                    gone = false
                })
            end
        end
    end
    raw_ui:release()

    self.captured = true
end

function UIDebris:update()
    super.update(self)
    if not self.captured then return end

    self.elapsed = (self.elapsed or 0) + DT
    local force_finish = self.elapsed >= 4.2

    local left = 0
    for _, chunk in ipairs(self.chunks) do
        if not chunk.gone then
            if force_finish then
                chunk.gone = true
            else
                left = left + 1
                if chunk.wait > 0 then
                    chunk.wait = chunk.wait - DT
                    chunk.x = chunk.x + MathUtils.random(-1.2, 1.2) * DTMULT
                else
                    chunk.vel = chunk.vel + 0.65 * DTMULT
                    chunk.angle = chunk.angle + chunk.spin * DTMULT

                    local dist = MathUtils.dist(chunk.x, chunk.y, self.mouth_x, self.mouth_y)
                    local dir = MathUtils.angle(chunk.x, chunk.y, self.mouth_x, self.mouth_y)
                    if dist > 140 then
                        dir = dir + 0.12
                    end

                    chunk.x = chunk.x + math.cos(dir) * chunk.vel * DTMULT
                    chunk.y = chunk.y + math.sin(dir) * chunk.vel * DTMULT

                    if dist < 95 then
                        chunk.size = MathUtils.clamp(dist / 95, 0.05, 1)
                    end

                    if dist <= 22 or chunk.vel * DTMULT >= dist then
                        chunk.gone = true
                        left = left - 1
                    end
                end
            end
        end
    end

    if left <= 0 then
        if self.on_done then
            self.on_done()
        end
        self:remove()
    end
end

function UIDebris:draw()
    if not self.captured then return end

    Draw.setColor(1, 1, 1, 1)
    for _, chunk in ipairs(self.chunks) do
        if not chunk.gone then
            Draw.draw(chunk.snap, chunk.quad, chunk.x, chunk.y, chunk.angle, chunk.size, chunk.size, chunk.ox, chunk.oy)
        end
    end

    super.draw(self)
end

return UIDebris
