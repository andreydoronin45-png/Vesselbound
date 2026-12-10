local KnightKris, super = Class(Actor, "knight_kris")

function KnightKris:init()
    super.init(self)
    self.name = "Kris"
    self.width = 42
    self.height = 48
    self.path = "enemies/knight_kris"
    self.default = "idle"
    self.voice = "kris"
    self.animations = {
        ["battle/idle"] = {"idle", 1/6, true},
        ["battle/attack"] = {"idle", 1/6, false},
        ["battle/disappear"] = {"disappear", 0.30 / 13, false},
        ["hurt"] = {"hurt", 0.09, false},
        ["overworld/idle"] = {"overworld_idle", 1/6, true},
    }


    self.offsets = { ["idle"] = {-42, -37} }
    for frame = 2, 9 do
        self.offsets["attack_" .. frame] = {-42, -37}
    end
    self.offsets["disappear"] = {-24, -15}
    self.offsets["hurt"] = {-11, -4}
    self.offsets["overworld_idle"] = {-4, -4}
    self.offsets["cyan_reappear"] = {-42, -37}
    self.offsets["cyan_followthrough"] = {-42, -37}
end

return KnightKris
