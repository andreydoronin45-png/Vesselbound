local actor, super = Class(Actor, "seth")

function actor:init()
    super.init(self)

    -- Display name (optional)
    self.name = "Seth"

    -- Width and height for this actor, used to determine its center
    self.width = 30
    self.height = 41

    -- Hitbox for this actor in the overworld (optional, uses width and height by default)
    self.hitbox = {7, 29, 22, 12}

    -- A table that defines where the Soul should be placed on this actor if they are a player.
    -- First value is x, second value is y.
    self.soul_offset = {15, 24}

    -- Color for this actor used in outline areas (optional, defaults to red)
    self.color = {175/255, 0, 255/255}

    -- Path to this actor's sprites (defaults to "")
    self.path = "party/seth/dark"
    -- This actor's default sprite or animation, relative to the path (defaults to "")
    self.default = "walk"

    -- Sound to play when this actor speaks (optional)
    self.voice = nil
    -- Path to this actor's portrait for dialogue (optional)
    self.portrait_path = nil
    -- Offset position for this actor's portrait (optional)
    self.portrait_offset = {-4,-4}

    -- Whether this actor as a follower will blush when close to the player
    self.can_blush = false

    -- Table of sprite animations
    self.animations = {
        -- Movement animations
        ["slide"]               = {"slide_new", 4/30, true},

        -- Battle animations
        ["battle/idle"]         = {"battle/idle", 1/6, true},

        ["battle/attack"]       = {"battle/attack", 1/15, false},
        ["battle/act"]          = {"battle/act", 1/15, false},
        ["battle/spell"]        = {"battle/spell1", 1/7, false},
        ["battle/spell_k"]       = {"battle/spell_k", 1/6, false},
        ["battle/item"]         = {"battle/item", 1/8, false, next="battle/idle"},
        ["battle/spell_ult"]    = {"battle/spell_ult", 1/8, false, next="battle/spell_ultend"},
        ["battle/spare"]        = {"battle/act", 1/15, false, next="battle/idle"},

        ["battle/attack_ready"] = {"battle/attackready", 0.2, true},
        ["battle/act_ready"]    = {"battle/actready", 0.2, true},
        ["battle/spell_ready"]  = {"battle/spellready", 0.6, true},
        ["battle/item_ready"]   = {"battle/itemready", 0.6, true},
        ["battle/defend_ready"] = {"battle/defend", 1/15, false},

        ["battle/act_end"]      = {"battle/actend", 1/15, false, next="battle/idle"},
        ["battle/spell_ultend"]  = {"battle/spell_ultend", 1, false, next="battle/idle"},

        ["battle/hurt"]         = {"battle/hurt", 1/15, false, temp=true, duration=0.5},
        ["battle/defeat"]       = {"battle/defeat", 1/15, false},
        ["battle/swooned"]      = {"battle/swoon", 1/15, false},

        ["battle/transition"]   = {"battle/transition_out", 0.2, true},
        ["battle/intro"]        = {"battle/intro", 1/15, false},
        ["battle/victory"]      = {"battle/victory", 1/5, false},
        ["battle/transition_out"] = {"battle/transition_out", 1/15, false},

        -- Cutscene animations
        ["jump_fall"]           = {"fall", 1/5, true},
        ["jump_ball"]           = {"ball", 1/15, true},
        ["jump_ball_slow"]      = {"ball", 4/30, true},

        ["panic"]              = {"panic", 1/15, false}
    }

    -- Tables of sprites to change into in mirrors
    self.mirror_sprites = {
        ["walk/down"] = "walk/up",
        ["walk/up"] = "walk/down",
        ["walk/left"] = "walk/left",
        ["walk/right"] = "walk/right",
    }

    -- Table of sprite offsets (indexed by sprite name)
    self.offsets = {
        -- Movement offsets
        ["walk/left"] = {0, 0},
        ["walk/right"] = {0, 0},
        ["walk/up"] = {0, 0},
        ["walk/down"] = {0, 0},

        ["walk_blush/down"] = {0, 0},

        ["slide"] = {0, 0},
        ["slide_animated"] = {-5, -2},
        ["slide_new"] = {-5, -2},

        -- Battle offsets
        ["battle/idle"] = {-5, -1},

        ["battle/attack"] = {-9, -6},
        ["battle/attackready"] = {-9, -6},
        ["battle/act"] = {-6, -2},
        ["battle/actend"] = {-6, -2},
        ["battle/actready"] = {-6, -2},
        ["battle/item"] = {1, 0},
        ["battle/itemready"] = {1, 0},
        ["battle/defend"] = {-2, 0},

        ["battle/defeat"] = {-8, -5},
        ["battle/hurt"] = {-5, -6},

        ["battle/intro"] = {-2, 0},
        ["battle/victory"] = {-3, 0},

        -- Climb offsets
        ["climb/climbing"] = {-5, -15},
        ["climb/fall"] = {-3, -14},
        ["climb/charge"] = {-4, -12},
        ["climb/charge_right"] = {-4, -12},
        ["climb/charge_left"] = {-4, -12},
        ["climb/slip_right"] = {-3, -13},
        ["climb/slip_left"] = {-2, -13},
        ["climb/jump_up"] = {-4, -13},
        ["climb/land_right"] = {-4, -13},
        ["climb/land_left"] = {-4, -13},

        -- Cutscene offsets
        ["panic"] = {-5, 0},
        ["pose"] = {-4, -2},

        ["fall"] = {-5, -6},
        ["ball"] = {1, 8},
        ["landed"] = {-4, -2},

        ["fell"] = {-14, 1},

        ["sword_jump_down"] = {-19, -5},
        ["sword_jump_settle"] = {-27, 4},
        ["sword_jump_up"] = {-17, 2},

        ["hug_left"] = {-4, -1},
        ["hug_right"] = {-2, -1},

        ["peace"] = {0, 0},
        ["rude_gesture"] = {0, 0},

        ["reach"] = {-3, -1},

        ["sit"] = {-3, 0},

        ["t_pose"] = {-4, 0},
    }


    self.animations["slide"] = {"slide_animated", 4/30, true}
    -- The x and y offsets of the ReviveSong spotlight
    self.spotlight_offset = { -3, -4 }
end

return actor
