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
    }


    self.offsets = { ["idle"] = {-42, -37} }
    for frame = 2, 9 do
        self.offsets["attack_" .. frame] = {-42, -37}
    end
    self.offsets["cyan_reappear"] = {-42, -37}
    self.offsets["cyan_followthrough"] = {-42, -37}
end

return KnightKris
