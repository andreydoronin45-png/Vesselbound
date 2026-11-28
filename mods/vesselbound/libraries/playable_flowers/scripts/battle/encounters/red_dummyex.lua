local RedDummy, super = Class(Encounter)

function RedDummy:init()
    super.init(self)

    -- Text displayed at the bottom of the screen at the start of the encounter
    self.text = "* The challenge beginsx3!"

    -- Battle music ("battle" is rude buster)
    self.music = "battle"
    -- Enables the purple grid battle background
    self.background = true

    -- Add the dummy enemy to the encounter (class is EnemyBattler file)
    self:addEnemy("red_dummy")

    --- Uncomment this line to add another!
    self:addEnemy("red_dummy")
    self:addEnemy("red_dummy")
end

return RedDummy
