---@class TerminalBackground : Object
---@overload fun(...) : TerminalBackground
local TerminalBackground, super = Class(Object)

function TerminalBackground:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)

    self.timer = 0
    self.boot_progress = 0

    self.depth_sprite = Assets.getTexture("IMAGE_DEPTH")
    self.depth_pieces = {}
    self.spawn_timer = 40 / 30
    self.OBM = 0.5

    self.music = Music()
    self.music:play("synthesis_loop")
    self.music:setVolume(0)

    if Assets.getSound("ui_select") then
        Assets.playSound("ui_select", 0.6, 0.75)
    end
end

function TerminalBackground:update()
    super.update(self)
    self.timer = self.timer + DTMULT

    if self.boot_progress < 1 then
        self.boot_progress = math.min(1, self.boot_progress + (DTMULT / 66))
        self.music:setVolume(self.boot_progress)
    end

    if self.depth_sprite then
        self.spawn_timer = self.spawn_timer + DT
        if self.spawn_timer >= (40 / 30) then
            self.spawn_timer = self.spawn_timer - (40 / 30)
            table.insert(self.depth_pieces, {
                timer = 0,
                alpha = 0.2,
                xstretch = 1,
                ystretch = 1,
                stretch_speed = 0.01 * self.OBM,
                o_insurance = 0,
                b_insurance = -0.2
            })
        end

        for i = #self.depth_pieces, 1, -1 do
            local piece = self.depth_pieces[i]
            piece.timer = piece.timer + DTMULT
            if piece.stretch_speed > 0 then
                piece.alpha = math.sin(piece.timer / 34) * 0.2
            end
            piece.ystretch = piece.ystretch + piece.stretch_speed * DTMULT
            piece.xstretch = piece.xstretch + piece.stretch_speed * DTMULT
            if piece.b_insurance < 0 then
                piece.b_insurance = piece.b_insurance + 0.01 * DTMULT
            end
            if piece.ystretch > 2 then
                piece.o_insurance = piece.o_insurance + 0.01 * DTMULT
                if piece.o_insurance >= 0.5 then
                    table.remove(self.depth_pieces, i)
                end
            end
        end
    end
end

function TerminalBackground:draw()
    super.draw(self)

    local p = self.boot_progress
    if p <= 0 then return end

    local open_h = math.min(1, p / 0.25)
    open_h = 1 - ((1 - open_h) ^ 3)

    local view_h = SCREEN_HEIGHT * open_h
    local view_y = (SCREEN_HEIGHT - view_h) / 2

    love.graphics.setColor(0.02, 0.005, 0.008, 1)
    love.graphics.rectangle("fill", 0, view_y, SCREEN_WIDTH, view_h)

    love.graphics.setScissor(0, view_y, SCREEN_WIDTH, view_h)

    if self.depth_sprite then
        local cx, cy = SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2
        local fade_in = math.min(1, p * 2)

        for _, piece in ipairs(self.depth_pieces) do
            if piece.timer > 2 then
                local a = ((0.2 + piece.alpha) - piece.o_insurance) + piece.b_insurance
                if a > 0 then
                    Draw.setColor(0.95, 0.1, 0.12, a * fade_in)

                    local sx = (1 + piece.xstretch) * 2
                    local sy = (1 + piece.ystretch) * 2

                    Draw.draw(self.depth_sprite, cx, cy, 0, sx, sy)
                    Draw.draw(self.depth_sprite, cx, cy, 0, -sx, sy)
                    Draw.draw(self.depth_sprite, cx, cy, 0, -sx, -sy)
                    Draw.draw(self.depth_sprite, cx, cy, 0, sx, -sy)
                end
            end
        end
    end

    if p < 0.3 then
        local flash_a = (1 - (p / 0.3)) * 0.85
        love.graphics.setColor(1.0, 0.35, 0.35, flash_a)
        love.graphics.rectangle("fill", 0, view_y, SCREEN_WIDTH, 3)
        love.graphics.rectangle("fill", 0, view_y + view_h - 3, SCREEN_WIDTH, 3)
    end

    local ui_a = math.max(0, math.min(1, (p - 0.45) / 0.55))
    if ui_a > 0 then
	Game:setBorder("terminal")
        local x1, y1 = 18, 18
        local x2, y2 = SCREEN_WIDTH - 18, SCREEN_HEIGHT - 18
        local w, h = x2 - x1, y2 - y1

        love.graphics.setLineWidth(2)
        love.graphics.setColor(0.95, 0.35, 0.38, 0.75 * ui_a)
        love.graphics.rectangle("line", x1, y1, w, h)

        local pad = 5
        love.graphics.setLineWidth(1)
        love.graphics.setColor(0.85, 0.2, 0.25, 0.4 * ui_a)
        love.graphics.rectangle("line", x1 + pad, y1 + pad, w - pad * 2, h - pad * 2)

        love.graphics.setColor(0.45, 0.05, 0.08, 0.7 * ui_a)
        love.graphics.rectangle("fill", x1 + pad + 6, y1 + pad + 4, 185, 18)

        love.graphics.setFont(Assets.getFont("main"))
        love.graphics.setColor(1.0, 0.88, 0.88, 0.9 * ui_a)

        local title = "WINGDINGS-OS // v6.66"
        local chars = math.floor(#title * ui_a)
        love.graphics.print(title:sub(1, chars), x1 + pad + 12, y1 + pad + 5, 0, 0.5, 0.5)

        if p >= 0.95 then
            local blink = math.floor(self.timer / 30) % 2 == 0 and " [ACTIVE]" or " [      ]"
            love.graphics.print("SOUL_LINK: SYNC" .. blink, x2 - pad - 205, y1 + pad + 5, 0, 0.5, 0.5)
        end

        local sub = "CHAMBER: 01-ALPHA // BIO-SYNTH"
        local sub_chars = math.floor(#sub * ui_a)
        love.graphics.print(sub:sub(1, sub_chars), x1 + pad + 10, y2 - pad - 18, 0, 0.5, 0.5)

        if p >= 0.9 then
            local box_w, box_h = 116, 56
            local bx = x2 - pad - box_w - 6
            local by = y2 - pad - box_h - 6

            local rune_w = 64
            local rx_box = bx - rune_w - 8

            love.graphics.setColor(0.14, 0.02, 0.03, 0.72 * ui_a)
            love.graphics.rectangle("fill", rx_box, by, rune_w, box_h)

            love.graphics.setLineWidth(1.5)
            love.graphics.setColor(0.95, 0.4, 0.42, 0.85 * ui_a)
            love.graphics.rectangle("line", rx_box, by, rune_w, box_h)

            local rx = rx_box + (rune_w / 2)
            local ry = by + 18
            local sc = 0.88

            local function drawMiniWing(dir)
                love.graphics.polygon("fill",
                    rx + 7 * dir * sc,  ry - 3 * sc,
                    rx + 14 * dir * sc, ry - 8 * sc,
                    rx + 28 * dir * sc, ry - 8 * sc,
                    rx + 21 * dir * sc, ry - 3 * sc
                )
                love.graphics.polygon("fill",
                    rx + 7 * dir * sc,  ry - 3 * sc,
                    rx + 22 * dir * sc, ry - 3 * sc,
                    rx + 16 * dir * sc, ry + 2 * sc,
                    rx + 7 * dir * sc,  ry + 2 * sc
                )
                love.graphics.polygon("fill",
                    rx + 7 * dir * sc,  ry + 2 * sc,
                    rx + 17 * dir * sc, ry + 2 * sc,
                    rx + 9 * dir * sc,  ry + 8 * sc,
                    rx + 7 * dir * sc,  ry + 5 * sc
                )
            end

            local tri_l = {
                rx - 9 * sc,  ry + 9 * sc,
                rx - 14 * sc, ry + 25 * sc,
                rx - 5 * sc,  ry + 25 * sc
            }
            local tri_r = {
                rx + 9 * sc,  ry + 9 * sc,
                rx + 5 * sc,  ry + 25 * sc,
                rx + 14 * sc, ry + 25 * sc
            }
            local tri_c = {
                rx - 4.5 * sc, ry + 17 * sc,
                rx + 4.5 * sc, ry + 17 * sc,
                rx,            ry + 33 * sc
            }

            love.graphics.setColor(1.0, 0.45, 0.45, 0.85 * ui_a)
            love.graphics.circle("fill", rx, ry, 5 * sc)
            drawMiniWing(-1)
            drawMiniWing(1)
            love.graphics.polygon("fill", tri_l)
            love.graphics.polygon("fill", tri_r)
            love.graphics.polygon("fill", tri_c)

            love.graphics.setColor(0.14, 0.02, 0.03, 0.72 * ui_a)
            love.graphics.rectangle("fill", bx, by, box_w, box_h)

            love.graphics.setLineWidth(1.5)
            love.graphics.setColor(0.95, 0.4, 0.42, 0.85 * ui_a)
            love.graphics.rectangle("line", bx, by, box_w, box_h)

            love.graphics.setScissor(bx + 2, by + 2, box_w - 4, box_h - 4)

            local patterns = {
                { 1,1,1,1,0,0,1,0,0,1,0,1,1,1,1 },
                { 1,1,0,1,1,1,1,0,0,0,1,1,0,1,0 },
                { 1,1,0,1,0,1,1,1,1,1,0,0,1,1,1 },
                { 1,1,0,1,1,1,0,1,0,0,1,0,1,0,1 },
                { 1,0,1,0,1,1,1,0,0,1,1,0,0,1,1 },
                { 1,1,0,1,1,1,0,0,1,0,1,1,1,0,0 },
                { 1,1,0,1,1,1,1,1,0,1,1,1,1,0,1 },
                { 1,1,0,1,1,1,1,0,0,1,0,1,1,0,0 },
                { 1,0,1,0,1,1,0,1,1,0,0,1,0,1,1 },
                { 1,0,1,1,0,1,0,1,0,0,1,0,1,1,0 },
                { 1,0,1,1,0,1,1,0,0,1,0,0,1,1,1 },
                { 1,1,1,1,0,1,1,1,0,1,0,1,0,0,1 }
            }

            local dash_w = 4
            local step_y = 4
            local speed = self.timer * 2.5
            local visible_rows = math.ceil(box_h / step_y) + 1

            for col = 1, 12 do
                local group_gap = (col > 6) and 8 or 0
                local col_x = bx + 7 + (col - 1) * 8 + group_gap
                local is_up = (col <= 6)
                local pat = patterns[col]
                local pat_len = #pat

                local raw_shift = speed + col * 7
                local sub_y = raw_shift % step_y
                if is_up then
                    sub_y = -sub_y
                end
                local index_offset = math.floor(raw_shift / step_y)
                if not is_up then
                    index_offset = -index_offset
                end

                for row = -1, visible_rows do
                    local idx = ((row + index_offset) % pat_len) + 1
                    if pat[idx] == 1 then
                        local draw_y = by + (row * step_y) + sub_y
                        local dist_top = draw_y - (by + 2)
                        local dist_bot = (by + box_h - 4) - draw_y

                        if dist_top > 0 and dist_bot > 0 then
                            local fade_top = math.min(1, dist_top / 14)
                            local fade_bot = math.min(1, dist_bot / 14)
                            local edge_alpha = fade_top * fade_bot

                            love.graphics.setColor(1.0, 0.45, 0.45, edge_alpha * 0.9 * ui_a)
                            love.graphics.rectangle("fill", col_x, draw_y, dash_w, 2)
                        end
                    end
                end
            end

            love.graphics.setScissor(0, view_y, SCREEN_WIDTH, view_h)
        end
    end

    love.graphics.setScissor()
end

function TerminalBackground:onRemove(parent)
    if self.music then
        self.music:stop()
    end
    super.onRemove(self)
end

return TerminalBackground
