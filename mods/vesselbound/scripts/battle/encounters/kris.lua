local kris, super = Class(Encounter)

function kris:init()
    super.init(self)


    self.text = "* When did you stop being yourself?"


    self.music = "battle"

    self.background = false


    self:addEnemy("kris")


end

return kris
