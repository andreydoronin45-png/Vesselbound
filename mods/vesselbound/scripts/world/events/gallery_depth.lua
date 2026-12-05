---@class GalleryDepth : Event
local GalleryDepth, super = Class(Event, "gallery_depth")

function GalleryDepth:init(data)
    super.init(self, data)

    self.bg_texture = Assets.getTexture("backgrounds/IMAGE_DEPTH_EXTEND_SEAMLESS")

    self.scroll_speed_x = 0.4
    self.scroll_speed_y = 0.4

    self.texture_scale = 2

    self.offset_x = 0
    self.offset_y = 0

    if self.bg_texture then
        self.bg_texture:setWrap("repeat", "repeat")

        self.bg_quad = love.graphics.newQuad(
            0, 0,
            SCREEN_WIDTH / self.texture_scale,
            SCREEN_HEIGHT / self.texture_scale,
            self.bg_texture:getWidth(),
            self.bg_texture:getHeight()
        )
    end

    self:setPosition(0, 0)
    self:setParallax(0, 0)
end

function GalleryDepth:onAdd(parent)
    super.onAdd(self, parent)
    self:setLayer(-10000)
end

function GalleryDepth:postLoad()
    super.postLoad(self)
    self:setLayer(-10000)
end

function GalleryDepth:update()
    super.update(self)

    if not self.bg_texture or not self.bg_quad then
        return
    end

    self.offset_x = self.offset_x + self.scroll_speed_x * DTMULT
    self.offset_y = self.offset_y + self.scroll_speed_y * DTMULT

    local tex_w = self.bg_texture:getWidth()
    local tex_h = self.bg_texture:getHeight()

    self.offset_x = self.offset_x % tex_w
    self.offset_y = self.offset_y % tex_h

    self.bg_quad:setViewport(
        -self.offset_x,
        -self.offset_y,
        SCREEN_WIDTH / self.texture_scale,
        SCREEN_HEIGHT / self.texture_scale,
        tex_w,
        tex_h
    )
end

function GalleryDepth:draw()
    super.draw(self)

    if self.bg_texture and self.bg_quad then
        Draw.setColor(1, 0.72, 0.72, 1)
        Draw.draw(self.bg_texture, self.bg_quad, 0, 0, 0, self.texture_scale, self.texture_scale)
        
        Draw.setColor(1, 1, 1, 1)
    end
end

return GalleryDepth
