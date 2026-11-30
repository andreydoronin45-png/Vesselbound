local RedDummy, super = Class(Encounter)

function RedDummy:init()
    super.init(self)

    
    self.text = "* The challenge beginsx3!"

    
    self.music = "battle"
    
    self.background = true

    
    self:addEnemy("red_dummy")

    
    self:addEnemy("red_dummy")
    self:addEnemy("red_dummy")
end

return RedDummy
