local map, super = Class(Map)

function map:onEnter()
    self.world:startCutscene("hospital_fountain_seal")
end

return map