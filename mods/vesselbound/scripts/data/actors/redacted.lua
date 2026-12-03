local actor, super = Class(Actor, "redacted")

function actor:init()
    super.init(self)


    self.name = "Dummy"


    self.width = 50
    self.height = 59


    self.color = {1, 0, 0}


    self.flip = nil


    self.path = "enemies/redacted"

    self.default = "idle"


    self.voice = "snd_ralsei_x"

    self.portrait_path = nil

    self.portrait_offset = nil


    self.can_blush = false


    self.talk_sprites = {}


    self.animations = {
        ["idle"] = {"idle", 1/6, true},

        ["spellcast"] = {"spellcast", 1/8, false},
    }


    self.offsets = {
        ["idle"] = {0, 0},
        ["spellcast"] = {0, 0},
    }
end

return actor
