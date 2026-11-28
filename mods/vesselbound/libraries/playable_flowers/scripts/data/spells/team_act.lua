local spell, super = Class(Spell, "team_act")

function spell:init()
    super.init(self)
    -- Display name
    self.name = "Team ACT"
    -- Name displayed when cast (optional)
    self.cast_name = nil

    self.effect = "?"
    -- Menu description
    self.description = "Peform a team ACT with your party"
    -- TP cost
    self.cost = 0

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "none"

    -- Tags that apply to this spell
    self.tags = {"buff"}
end


function spell:getCastMessage(user, target)
    return "* "..user.chara:getName().." casts "..self:getCastName()
end



function spell:onCast(user, target)
    user:explode()
end

return spell