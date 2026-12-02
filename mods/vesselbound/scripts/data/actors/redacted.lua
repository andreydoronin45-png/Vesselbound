local actor, super = Class(Actor, "redacted")

function actor:init()
    super.init(self)

    -- Display name (optional)
    self.name = "Dummy"

    -- Width and height for this actor, used to determine its center
    self.width = 50
    self.height = 59

    -- Color for this actor used in outline areas (optional, defaults to red)
    self.color = {1, 0, 0}

    -- Whether this actor flips horizontally (optional, values are "right" or "left", indicating the flip direction)
    self.flip = nil

    -- Path to this actor's sprites (defaults to "")
    self.path = "enemies/redacted"
    -- This actor's default sprite or animation, relative to the path (defaults to "")
    self.default = "idle"

    -- Sound to play when this actor speaks (optional)
    self.voice = "snd_ralsei_x"
    -- Path to this actor's portrait for dialogue (optional)
    self.portrait_path = nil
    -- Offset position for this actor's portrait (optional)
    self.portrait_offset = nil

    -- Whether this actor as a follower will blush when close to the player
    self.can_blush = false

    -- Table of talk sprites and their talk speeds (default 0.25)
    self.talk_sprites = {}

    -- Table of sprite animations
    self.animations = {
        ["idle"] = {"idle", 1/6, true},
        -- Трехкадровая анимация каста заклинания (файлы spellcast_1.png, spellcast_2.png, spellcast_3.png)
        ["spellcast"] = {"spellcast", 1/8, false},
    }

    -- Table of sprite offsets (indexed by sprite name)
    self.offsets = {
        ["idle"] = {0, 0},
        ["spellcast"] = {0, 0},
    }
end

return actor
