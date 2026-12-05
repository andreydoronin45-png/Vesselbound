-- A severed hand crawling along the bottom of the box. Some of them hop.
local Crawl, super = Class(Bullet)

function Crawl:init(x, y, dir, speed, hop)
    super.init(self, x, y, "bullets/tainted/crawl")
    self:setScale(2, 2)
    if dir < 0 then self.scale_x = -2 end
    self.physics.speed_x = dir * speed
    self.hop = hop
    self.base_y = y
    self.t = 0
end

function Crawl:update()
    super.update(self)
    self.t = self.t + DT
    -- finger-walk animation
    local f = math.floor(self.t / 0.1) % 3 + 1
    if f ~= self.frame_shown then self.frame_shown = f; self:setSprite("bullets/tainted/crawl_" .. f) end
    -- finger-walk wobble
    self.y = self.base_y + math.abs(math.sin(self.t * 12)) * -3
    if self.hop and (self.t % 1.2) > 0.85 then
        local p = ((self.t % 1.2) - 0.85) / 0.35
        self.y = self.base_y - math.sin(p * math.pi) * 60
    end
end

return Crawl
