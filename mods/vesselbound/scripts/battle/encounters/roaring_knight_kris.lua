local KnightEncounter, super = Class(Encounter)

function KnightEncounter:init()
    super.init(self)
    self.text = "* The last prophecy..."
    self.music = "blackened_knife"
    self.background = false
    self:addEnemy("roaring_knight_kris")
end


function KnightEncounter:registerActionButtons()
end


function KnightEncounter:createSoul(x, y, color)
    local soul = CyanSoul(x, y, color)
    soul:setCyanActive(false)
    return soul
end

return KnightEncounter
