local actor, super = Class(Actor, "castle_town/mrelegance")

function actor:init()
    super.init(self)

    
    self.name = "Mr. Elegance"

    
    self.width = 29
    self.height = 31

    
    self.hitbox = {2, 20, 24, 11}

    
    self.color = {0, 0, 0}

    
    self.flip = nil

    
    self.path = "world/castle_town/npcs/mrelegance"
    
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