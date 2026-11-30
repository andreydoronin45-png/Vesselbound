local actor, super = Class(Actor, "red_dummy")

function actor:init()
    super.init(self)

    
    self.name = "Red Dummy"

    
    self.width = 27
    self.height = 45

    
    self.hitbox = { 0, 25, 19, 14 }

    
    self.color = { 1, 0, 0 }

    
    self.flip = nil

    
    self.path = "enemies/red_dummy"
    
    self.default = "idle"

    
    self.voice = nil
    
    self.portrait_path = nil
    
    self.portrait_offset = nil

    
    self.can_blush = false

    
    self.talk_sprites = {}

    
    self.animations = {
        
        
        ["idle"] = { "idle", 0.25, true },
    }

    
    self.offsets = {
        
        ["idle"] = { 0, 0 },
    }
end

return actor
