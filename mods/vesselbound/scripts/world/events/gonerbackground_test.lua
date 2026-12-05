---@class GonerBackgroundTest : Event
local GonerBackgroundTest, super = Class(Event)

local GonerPiece, piece_super = Class(Object)

function GonerPiece:init(sprite)
    piece_super.init(self, 160, 120)
    self.debug_select = false

    self.sprite = sprite

    local tex_w = sprite and sprite:getWidth() or 275
    local tex_h = sprite and sprite:getHeight() or 152
    self.base_ratio_x = 160 / tex_w
    self.base_ratio_y = 120 / tex_h

    self.xstretch = 1
    self.ystretch = 1
    self.stretch_speed = 0.005
    self.inherit_color = true

    self.life_progress = 0
    self.life_duration = 280
    self.max_alpha = 0.4
end

function GonerPiece:update()
    self.life_progress = self.life_progress + (DTMULT / self.life_duration)

    if self.life_progress >= 1 then
        self:remove()
        return
    end

    self.xstretch = self.xstretch + self.stretch_speed * DTMULT
    self.ystretch = self.ystretch + self.stretch_speed * DTMULT

    piece_super.update(self)
end

function GonerPiece:draw()
    if self.sprite then
        local r, g, b = self:getDrawColor()
        local p_alpha = self.parent and (select(4, self.parent:getDrawColor())) or 1

        local smooth_curve = 0.5 * (1 - math.cos(self.life_progress * math.pi * 2))
        local final_alpha = smooth_curve * self.max_alpha * p_alpha

        Draw.setColor(r, g, b, final_alpha)

        local scale_x = (1 + self.xstretch) * self.base_ratio_x
        local scale_y = (1 + self.ystretch) * self.base_ratio_y

        Draw.draw(self.sprite, 0, 0, 0,  scale_x,  scale_y)
        Draw.draw(self.sprite, 0, 0, 0, -scale_x,  scale_y)
        Draw.draw(self.sprite, 0, 0, 0, -scale_x, -scale_y)
        Draw.draw(self.sprite, 0, 0, 0,  scale_x, -scale_y)

        Draw.setColor(1, 1, 1, 1)
    end
end

local PersistentGonerBG, bg_super = Class(Object)

function PersistentGonerBG:init()
    bg_super.init(self, 0, 0)

    self.persistent = true

    self:setScale(2)
    self:setParallax(0, 0)
    self:setLayer((WORLD_LAYERS["bottom"] or 0) - 1)

    self.sprite = Assets.getTexture("backgrounds/IMAGE_DEPTH_5-export")
    if not self.sprite then
        local path = Mod.info.path .. "/assets/sprites/backgrounds/IMAGE_DEPTH_5-export.png"
        if love.filesystem.getInfo(path) then
            self.sprite = love.graphics.newImage(path)
        end
    end

    self.OBM = 0.5
    self.ob_depth = 0
    self.allowed_in_current_map = true

    self.timer = Timer()
    self.timer:every(40 / 30, function()
        self.ob_depth = self.ob_depth - 0.001
        local piece = self:addChild(GonerPiece(self.sprite))
        piece.stretch_speed = 0.01 * self.OBM
        piece.layer = self.ob_depth
    end)
    self:addChild(self.timer)
end

function PersistentGonerBG:update()
    bg_super.update(self)

    if Game.world and Game.world.map and not self.allowed_in_current_map then
        if Game.world.persistent_goner_bg == self then
            Game.world.persistent_goner_bg = nil
        end
        self:remove()
    end
end

function GonerBackgroundTest:init(data)
    super.init(self, data)
    self.visible = false
end

function GonerBackgroundTest:onAdd(parent)
    super.onAdd(self, parent)

    if Game.world then
        if not Game.world.persistent_goner_bg or Game.world.persistent_goner_bg:isRemoved() then
            local bg = PersistentGonerBG()
            Game.world:addChild(bg)
            Game.world.persistent_goner_bg = bg
        end

        Game.world.persistent_goner_bg.allowed_in_current_map = true
    end
end

function GonerBackgroundTest:onRemove(parent)
    super.onRemove(self, parent)
    if Game.world and Game.world.persistent_goner_bg then
        Game.world.persistent_goner_bg.allowed_in_current_map = false
    end
end

return GonerBackgroundTest
