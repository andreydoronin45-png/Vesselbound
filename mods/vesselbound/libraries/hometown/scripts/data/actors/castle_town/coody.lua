local actor, super = Class(Actor, "castle_town/coody")

function actor:init()
    super.init(self)

    
    self.name = "Coody"

    
    self.width = 44
    self.height = 33

    
    self.hitbox = {5, 15, 34, 18}

    
    self.color = {0, 0, 0}

    
    self.flip = nil

    
    self.path = "world/castle_town/npcs/coody"
    
    self.default = "idle"

    
    self.voice = nil
    
    self.portrait_path = nil
    
    self.portrait_offset = nil

    
    self.can_blush = false

    
    self.talk_sprites = {
        ["idle"] = 0.25
    }

    
    self.animations = {}

    
    self.offsets = {}
end

return actor