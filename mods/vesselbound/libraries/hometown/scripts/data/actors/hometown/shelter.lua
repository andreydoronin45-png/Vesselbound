local actor, super = Class(Actor, "shelter")

function actor:init()
    super.init(self)

    
    self.name = "Shelter"

    
    self.width = 196
    self.height = 120

    
    self.hitbox = {0, 0, 0, 0}

    
    self.color = {1, 1, 0}

    
    self.flip = nil

    
    self.path = "world/npcs/hometown/shelter"
    
    self.default = "closed"

    
    self.voice = nil
    
    self.portrait_path = nil
    
    self.portrait_offset = nil

    
    self.can_blush = false

    
    self.talk_sprites = {}

    
    self.animations = {}

    
    self.offsets = {}
end

return actor