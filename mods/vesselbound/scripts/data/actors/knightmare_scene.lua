local actor, super = Class(Actor, "knightmare_scene")
function actor:init()
    super.init(self)
    self.name = "Kris"
    self.width, self.height = 64, 64
    self.path = "cutscene/knightmare"
    self.default = "back_1"
    self.portrait_path = "face/knightmare_dialogue"
    self.portrait_offset = {-14, -10}
    self.voice = "kris"
end
return actor
