local actor, super = Class(Actor, "tainted_vessel")
function actor:init()
    super.init(self)
    self.name = "Tainted Vessel"
    self.width = 50
    self.height = 49
    self.hitbox = {14, 36, 26, 13}
    self.path = "enemies/tainted_vessel"
    self.default = "idle"
    self.animations = {
        ["idle"] = {"idle", 0.22, true},
        ["hurt"] = {"hurt", 1, true},
        ["attack"] = {"attack", 0.12, true},
    }
end
return actor
