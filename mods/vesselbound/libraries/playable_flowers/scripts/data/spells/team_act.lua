local spell, super = Class(Spell, "team_act")

function spell:init()
    super.init(self)
    
    self.name = "Team ACT"
    
    self.cast_name = nil

    self.effect = "?"
    
    self.description = "Peform a team ACT with your party"
    
    self.cost = 0

    
    self.target = "none"

    
    self.tags = {"buff"}
end


function spell:getCastMessage(user, target)
    return "* "..user.chara:getName().." casts "..self:getCastName()
end



function spell:onCast(user, target)
    user:explode()
end

return spell