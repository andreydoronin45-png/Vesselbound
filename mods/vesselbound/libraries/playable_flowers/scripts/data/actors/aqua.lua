local actor, super = Class(Actor, "aqua")

function actor:init()
    super.init(self)

    -- Display name (optional)
    self.name = "Aqua"

    -- Width and height for this actor, used to determine its center
    self.width = 20
    self.height = 36

    -- Hitbox for this actor in the overworld (optional, uses width and height by default)
    self.hitbox = {0, 28, 20, 10}

    -- A table that defines where the Soul should be placed on this actor if they are a player.
    -- First value is x, second value is y.
    self.soul_offset = {12, 12}

    -- Color for this actor used in outline areas (optional, defaults to red)
    self.color = {0,255/255, 255/255}

    -- Path to this actor's sprites (defaults to "")
    self.path = "party/aqua/dark"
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
        ["battle/spell"]        = {"battle/act", 1/15, false},
        ["battle/item"]         = {"battle/item", 1/8, false, next="battle/idle"},
        ["battle/spare"]        = {"battle/act", 1/15, false, next="battle/idle"},

        ["battle/attack_ready"] = {"battle/attackready", 0.2, true},
        ["battle/act_ready"]    = {"battle/actready", 0.2, true},
        ["battle/spell_ready"]  = {"battle/team", 0.6, true},
        ["battle/item_ready"]   = {"battle/itemready", 0.6, true},
        ["battle/defend_ready"] = {"battle/defend", 1/15, false},

        ["battle/act_end"]      = {"battle/actend", 1/15, false, next="battle/idle"},

        -- patience
        ["battle/spell_ult_a"] = {"battle/spell_ult_a", 1/8, false, next="battle/spell_ult_b"},
        ["battle/spell_ult_b"] = {"battle/spell_ult_b", 1/8, true},
        ["battle/spell_ult_c"] = {"battle/spell_ult_c", 1/10, false},

        -- team acts
        ["battle/team_ready"] = {"battle/team", 1/10, false},
        ["team/nerd"]         = {"team/nerd", 1/10, false},
        ["team/baking"]       = {"team/baking", 1/10, false},
        ["team/cake"]         = {"team/cake", 0.85, false},
        ["team/punch_a"]      = {"team/punch_a", 1/10, false},
        ["team/punch_b"]      = {"team/punch_b", 1/10, false},
        ["team/punch_c"]      = {"team/punch_c", 1/10, false},

        ["battle/hurt"]         = {"battle/hurt", 1/15, false, temp=true, duration=0.5},
        ["battle/defeat"]       = {"battle/defeat", 1/15, false},
        ["battle/swooned"]      = {"battle/swoon", 1/15, false},

        ["battle/transition"]   = {"battle/transition_out", 0.2, true},
        ["battle/intro"]        = {"battle/intro", 1/15, false},
        ["battle/victory"]      = {"battle/victory", 1/5, true},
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
        ["battle/idle"] = {-5, 0},

        ["battle/attack"] = {-6, -10},
        ["battle/attackready"] = {-6, -10},
        ["battle/act"] = {4, -5},
        ["battle/actend"] = {4, -5},
        ["battle/actready"] = {4, -5},
        ["battle/item"] = {1, -16},
        ["battle/itemready"] = {1, -16},
        ["battle/defend"] = {4, -4},

        ["battle/defeat"] = {2, 0},
        ["battle/hurt"] = {2, 0},

        ["battle/intro"] = {0, 0},
        ["battle/victory"] = {-4, -6},

        ["battle/spell_ult_a"] = {-4,-45},
        ["battle/spell_ult_b"] = {-4,-45},
        ["battle/spell_ult_c"] = {-4,-50},


        -- team acts
        ["battle/team"] = {4,-4},
        ["team/cake"] = {-12, -10},
        ["team/nerd"] = {-1, -1},
        ["team/punch_a"] = {-3, -10},
        ["team/punch_b"]   = {-3, -10},
        ["team/punch_c"] = {-3, -18}, --add8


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
