local actor, super = Class(Actor, "sans")

function actor:init()
    super.init(self)

    
    self.name = "sans."

    
    self.width = 25
    self.height = 32

    
    self.hitbox = {0, 16, 25, 16}

    
    self.color = {1, 0, 0}

    
    self.flip = nil

    
    self.path = "world/npcs/sans"
    
    self.month = tonumber(os.date("%m"))
    self.day = tonumber(os.date("%d"))
    if self.month == 10 and self.day == 31 then
        self.default = "sumpkin"
    else
        self.default = "walk"
    end

    
    self.voice = "sans"

    self.font = "sans"
    
    self.portrait_path = "face/sans"
    
    self.portrait_offset = {-3, 0}

    
    self.can_blush = false

    
    self.animations = {
        ["shrug"] = {"shrug", 1, true},
    }
    

    
    self.offsets = {
        ["shrug"] = {-3, 0},
        ["icecream_1"] = {-2, 0},
        ["icecream_2"] = {-2, 0},
        ["icecream_3"] = {-2, 0},
        ["icecream_4"] = {-2, 0},
        ["icecream_5"] = {-2, 0},
        ["bike"] = {0, -4},
    }

    self.taunt_sprites = {"shrug", "sleeping", "eyes", "bike", "wink"}

    self.voice_timer = 0
end

function actor:onWorldUpdate(chara)
    self.voice_timer = MathUtils.approach(self.voice_timer, 0, DTMULT)
end

function actor:onTextSound()
    if self.voice_timer == 0 then
        Assets.stopAndPlaySound("voice/sans")
        self.voice_timer = 2
    end
    return true
end

return actor