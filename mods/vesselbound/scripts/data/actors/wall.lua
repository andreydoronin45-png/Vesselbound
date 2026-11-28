local actor, super = Class(Actor, "wall")

function actor:init()
    super.init(self)


    self.name = "Wall"


    self.width = 60
    self.height = 70


    self.hitbox = { 0, 50, 60, 20 }


    self.color = { 1, 0, 0 }


    self.flip = nil


    self.path = "npcs/wall"

    self.default = ""


    self.voice = nil

    self.portrait_path = nil

    self.portrait_offset = nil


    self.can_blush = false


    self.talk_sprites = {
        [""] = 0.2
    }


    self.animations = {}


    self.offsets = {}
end

return actor
