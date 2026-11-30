local actor, super = Class(Actor, "noelle_dark_transition")

function actor:init()
    super.init(self)

    
    self.width = 23
    self.height = 46

    
    self.path = "party/noelle/dark_transition"
    
    self.default = "run"
end

return actor