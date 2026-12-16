---@class DeviceGonerMaker : Object
---@overload fun(...) : DeviceGonerMaker
local DeviceGonerMaker, super = Class(Object)

function DeviceGonerMaker:init(x, y)
    super.init(self, x or (SCREEN_WIDTH / 2), y or 110)
    self:setParallax(0, 0)

    self:setScale(1, 1)
    self:setOrigin(0, 0)

    self.siner = 0
    self.HEADMAX = 7
    self.BODYMAX = 6
    self.LEGSMAX = 4

    self.PART = {
        [0] = Game:getFlag("head", 0),
        [1] = Game:getFlag("torso", 0),
        [2] = Game:getFlag("legs", 0)
    }

    self.PARTMAX = {
        [0] = self.HEADMAX,
        [1] = self.BODYMAX,
        [2] = self.LEGSMAX
    }

    self.s = 0
    self.PARTX = { [0] = 0, [1] = 0, [2] = 0 }
    self.IDEALX = { [0] = 0, [1] = 0, [2] = 0 }

    for i = 0, 2 do
        self.IDEALX[i] = self.PART[i] * -100
        self.PARTX[i] = self.IDEALX[i]
    end

    self.LOCK = { [0] = 0, [1] = 0, [2] = 0 }
    self.FINISH = 0
    self.ONEBUFFER = 10
    self.CANCEL = 0
    self.FADEBUFFER = 10
    self.STEP = 1
    self.NAMEFADE = 0
    self.SY = { [0] = 0, [1] = 0, [2] = 0 }

    self.scan_progress = 0   
    self.confirm_flash = 0  

    self.color = { 1, 1, 1 }
    self.width = 19
    self.height = 37

    self.soul_blur = Assets.getTexture("player/heart_blur")

    self.sprites = { [0] = {}, [1] = {}, [2] = {} }
    self.ex_sprites = {}

    for i = 0, self.PARTMAX[0] do
        self.sprites[0][i] = Assets.getTexture("party/vessel/dark/heads/" .. i .. "/walk/down_1")
            or Assets.getTexture("party/vessel/dark/heads/" .. i .. "/walk/down")
            or Assets.getTexture("party/vessel/light/heads/" .. i .. "/walk/down_1")
            or Assets.getTexture("party/vessel/light/heads/" .. i .. "/walk/down")

        self.ex_sprites[i] = Assets.getTexture("party/vessel/dark/exheads/" .. i .. "/walk/down_1")
            or Assets.getTexture("party/vessel/dark/exheads/" .. i .. "/walk/down")
            or Assets.getTexture("party/vessel/light/exheads/" .. i .. "/walk/down_1")
            or Assets.getTexture("party/vessel/light/exheads/" .. i .. "/walk/down")
    end

    for i = 0, self.PARTMAX[1] do
        self.sprites[1][i] = Assets.getTexture("party/vessel/light/torsos/" .. i .. "/walk/down_1")
            or Assets.getTexture("party/vessel/light/torsos/" .. i .. "/walk/down")
            or Assets.getTexture("party/vessel/dark/torsos/" .. i .. "/walk/down_1")
            or Assets.getTexture("party/vessel/dark/torsos/" .. i .. "/walk/down")
    end

    for i = 0, self.PARTMAX[2] do
        self.sprites[2][i] = Assets.getTexture("party/vessel/light/legs/" .. i .. "/walk/down_1")
            or Assets.getTexture("party/vessel/light/legs/" .. i .. "/walk/down")
            or Assets.getTexture("party/vessel/dark/legs/" .. i .. "/walk/down_1")
            or Assets.getTexture("party/vessel/dark/legs/" .. i .. "/walk/down")
    end
end

function DeviceGonerMaker:update()
    super.update(self)

    self.siner = self.siner + DTMULT
    self.x = self.init_x + (math.sin(self.siner / 24) * 4)
    self.y = self.init_y + (math.cos(self.siner / 30) * 4)

    if self.scan_progress < 1 then
        self.scan_progress = math.min(1, self.scan_progress + (DTMULT / 18))
    end

    if self.confirm_flash > 0 then
        self.confirm_flash = math.max(0, self.confirm_flash - (DTMULT / 12))
    end

    if self.FINISH == 0 and self.ONEBUFFER < 0 and self.CANCEL == 0 and self.s >= 0 and self.s <= 2 then
        if Input.pressed("left", true) then
            if self.PART[self.s] > 0 then
                self.PART[self.s] = self.PART[self.s] - 1
                Assets.playSound("ui_move")
            end
        end

        if Input.pressed("right", true) then
            if self.PART[self.s] < self.PARTMAX[self.s] then
                self.PART[self.s] = self.PART[self.s] + 1
                Assets.playSound("ui_move")
            end
        end

        if Input.pressed("confirm") and self.LOCK[self.s] == 1 then
            self.FINISH = 1
            self.confirm_flash = 1
            Assets.playSound("ui_select")
            if self.s == 0 then
                Game:setFlag("head", self.PART[self.s])
            elseif self.s == 1 then
                Game:setFlag("torso", self.PART[self.s])
            elseif self.s == 2 then
                Game:setFlag("legs", self.PART[self.s])
            end
        end
    end

    for i = 0, 2 do
        if self.PART[i] > self.PARTMAX[i] then
            self.PART[i] = self.PARTMAX[i]
        end
        if self.PART[i] < 0 then
            self.PART[i] = 0
        end

        self.IDEALX[i] = self.PART[i] * -100
        local dist = math.abs(self.IDEALX[i] - self.PARTX[i])

        if self.PARTX[i] ~= self.IDEALX[i] then
            local speed = 20
            if dist > 100 then speed = speed + 20 end
            if dist > 200 then speed = speed + 20 end
            if dist > 300 then speed = speed + 20 end

            local step_move = speed * DTMULT
            if step_move >= dist then
                self.PARTX[i] = self.IDEALX[i]
            elseif self.PARTX[i] < self.IDEALX[i] then
                self.PARTX[i] = self.PARTX[i] + step_move
            else
                self.PARTX[i] = self.PARTX[i] - step_move
            end
        end

        self.LOCK[i] = (self.PARTX[i] == self.IDEALX[i]) and 1 or 0
    end

    self.ONEBUFFER = self.ONEBUFFER - DTMULT

    if self.FADEBUFFER > 0 and self.FINISH <= 0 then
        self.FADEBUFFER = math.max(0, self.FADEBUFFER - DTMULT)
    end
    if self.FINISH == 1 then
        self.FADEBUFFER = self.FADEBUFFER + DTMULT
    end
    if self.FADEBUFFER > 12 then
        self:remove()
    end
end

function DeviceGonerMaker:drawPart(k, idx, dx, dy)
    local tex = self.sprites[k][idx]
    if tex then
        Draw.draw(tex, dx - (tex:getWidth() * 2), dy, 0, 4, 4)
    end
    if k == 0 and self.ex_sprites[idx] then
        local ex = self.ex_sprites[idx]
        Draw.draw(ex, dx - (ex:getWidth() * 2), dy, 0, 4, 4)
    end
end

function DeviceGonerMaker:draw()
    super.draw(self)

    local FA = math.min(1, (12 - self.FADEBUFFER) / 12)
    if FA <= 0 then return end

    for k = 0, self.STEP - 1 do
        if self.LOCK[k] == 1 then
            Draw.setColor(1, 1, 1, 0.4 * FA)
            local s_size = math.abs(math.sin(self.siner / 16) / 6)
            self:drawPart(k, self.PART[k], (s_size * self.width * 2), self.SY[k] + (s_size * self.height * 2))
            s_size = math.abs(math.sin(self.siner / 21) / 6)
            self:drawPart(k, self.PART[k], -(s_size * self.width * 2), self.SY[k] - (s_size * self.height * 2))
        end
    end

    if self.CANCEL == 0 and self.soul_blur then
        local ox = self.init_x - self.x
        local oy = (self.init_y - self.y) - 48
        Draw.setColor(1, 0, 0, 1 * FA)
        Draw.draw(self.soul_blur, ox - self.soul_blur:getWidth(), oy, 0, 2, 2)
    end

    local order = { 2, 1, 0 }
    local full_h = self.height * 4

    for _, j in ipairs(order) do
        if j < self.STEP then
            local is_scanning = (self.s == j and self.scan_progress < 1)
            if is_scanning then
                local sx, sy = self:getScreenPos()
                love.graphics.setScissor(0, sy, SCREEN_WIDTH, full_h * self.scan_progress)
            end

            if self.s == j then
                for i = 0, self.PARTMAX[j] do
                    local offset_x = self.PARTX[j] + (i * 100)
                    local alpha = 1 - (math.abs(offset_x) / 240)
                    if alpha > 0 then
                        local flash = (i == self.PART[j]) and self.confirm_flash or 0
                        Draw.setColor(
                            math.min(1, self.color[1] + flash),
                            math.min(1, self.color[2] + flash * 0.4),
                            math.min(1, self.color[3] + flash * 0.4),
                            alpha * FA
                        )
                        self:drawPart(j, i, offset_x, self.SY[j])
                    end
                end
            else
                Draw.setColor(self.color[1], self.color[2], self.color[3], 1 * FA)
                self:drawPart(j, self.PART[j], 0, self.SY[j])
            end

            if is_scanning then
                love.graphics.setScissor()
                local beam_y = self.SY[j] + (full_h * self.scan_progress)
                Draw.setColor(1, 0.2, 0.25, 0.9 * FA)
                love.graphics.rectangle("fill", -55, beam_y - 2, 110, 3)
            end
        end
    end

    if self.confirm_flash > 0 then
        local w = (1 - self.confirm_flash) * 180
        Draw.setColor(1, 0.25, 0.25, self.confirm_flash * 0.8)
        love.graphics.rectangle("fill", -w, (full_h / 2) - 2, w * 2, 4)
    end
end

return DeviceGonerMaker
