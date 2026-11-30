local actor, super = Class(Actor, "green")

function actor:init()
    super.init(self)

    
    self.name = "Green"

    
    self.width = 31
    self.height = 48

    
    self.hitbox = {3, 38, 22, 9}

    
    
    self.soul_offset = {15, 24}

    
    self.color = {130/255, 230/255, 130/255}

    
    self.path = "party/green/dark"
    
    self.default = "walk"

    
    self.voice = nil
    
    self.portrait_path = nil
    
    self.portrait_offset = nil

    
    self.can_blush = false

    
    self.animations = {
        
        ["slide"]               = {"slide_new", 4/30, true},
        ["hide"]                = {"hide", 4/30, false},

        
        ["battle/idle"]         = {"battle/idle", 1/6, true},

        ["battle/attack"]       = {"battle/attack", 1/15, false},
        ["battle/act"]          = {"battle/act", 1/15, false},
        ["battle/spell"]        = {"battle/spell", 1/7, false, next ="battle/spellend"},
        ["battle/item"]         = {"battle/item", 1/8, false, next="battle/idle"},
        ["battle/spell_ult"]    = {"battle/spell_ult", 1/7, false, next ="battle/spell_ultend"},
        ["battle/spare"]        = {"battle/spare", 1/8, false},

        ["battle/attack_ready"] = {"battle/attackready", 0.2, true},
        ["battle/act_ready"]    = {"battle/actready", 0.2, true},
        ["battle/spell_ready"]  = {"battle/spellready", 0.6, true},
        ["battle/spell_ultpause"]  = {"battle/spell_ultpause", 4, false, next ="battle/spell_ult"},
        ["battle/spell_ultready"]  = {"battle/spell_ultready", 0.6, false},
        ["battle/item_ready"]   = {"battle/itemready", 0.6, true},
        ["battle/defend_ready"] = {"battle/defend", 1/15, false},

        ["battle/act_end"]      = {"battle/actend", 1/15, false, next="battle/idle"},
        ["battle/spellend"]        = {"battle/spell", 1/7, false},
        ["battle/spell_ultend"]  = {"battle/spell_ultend", 0.5, false, next="battle/idle"},

        ["battle/hurt"]         = {"battle/hurt", 1/15, false, temp=true, duration=0.5},
        ["battle/defeat"]       = {"battle/defeat", 1/15, false},
        ["battle/swooned"]      = {"battle/defeat", 1/15, false},

        ["battle/transition"]   = {"battle/transition_out", 0.2, true},
        ["battle/intro"]        = {"battle/intro", 1/15, false},
        ["battle/victory"]      = {"battle/victory", 1/5, false},
        ["battle/transition_out"] = {"battle/transition_out", 1/15, false},

        
        ["jump_fall"]           = {"fall", 1/5, true},
        ["jump_ball"]           = {"ball", 1/15, true},
        ["jump_ball_slow"]      = {"ball", 4/30, true},
    }

    
    self.mirror_sprites = {
        ["walk/down"] = "walk/up",
        ["walk/up"] = "walk/down",
        ["walk/left"] = "walk/left",
        ["walk/right"] = "walk/right",
    }

    
    self.offsets = {
        
        ["walk/left"] = {0, 0},
        ["walk/right"] = {0, 0},
        ["walk/up"] = {0, 0},
        ["walk/down"] = {0, 0},

        ["walk_blush/down"] = {0, 0},

        ["slide"] = {0, 0},
        ["slide_animated"] = {-5, -2},
        ["slide_new"] = {-5, -2},

        
        ["battle/idle"] = {-10, -1},

        ["battle/attack"] = {-21, -10},
        ["battle/attackready"] = {-18, -10},
        ["battle/act"] = {-9, 0},
        ["battle/actend"] = {-9, 0},
        ["battle/actready"] = {-9, 0},
        ["battle/item"] = {-6, -0},
        ["battle/itemready"] = {-6, -0},
        ["battle/defend"] = {-24, -9},
        ["battle/spell"] = {-8,-4},
        ["battle/spellend"] = {-8,-4},
        
        ["battle/spell_ultpause"] = {-7,-8},
        ["battle/spell_ultready"] = {-7,-8},
        ["battle/spell_ult"] = {-7,-8},
        ["battle/spell_ultend"] = {-7,-8},

        ["battle/defeat"] = {-13, -5},
        ["battle/hurt"] = {-10, -6},

        ["battle/intro"] = {-2, 0},
        ["battle/victory"] = {-9, 0},

        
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
    
    self.spotlight_offset = { -1, -2 }
end

return actor
