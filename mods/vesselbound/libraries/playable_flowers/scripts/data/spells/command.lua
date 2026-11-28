local spell, super = Class(Spell, "command")

function spell:init()
    super.init(self)

    -- Display name
    self.name = "Command"
    -- Name displayed when cast (optional)
    self.cast_name = nil
    self.color = {1, 0.2, 0.2}

    -- Battle description
    self.effect = "Buff\nAttack"

    -- Menu description
    self.description = "Command your ally to fight. reviving them and increasing their Attack for 3 turns"

    -- TP cost
    self.cost = 64

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "ally"

    -- Tags that apply to this spell
    self.tags = {"heal", "buff"}
end


function spell:getCastMessage(user, target)
    local _, yellowhat_count = user.chara:checkArmor("yellowhat")
    local number = math.ceil(math.ceil(user.chara:getStat("attack")/ 2) * (1+(yellowhat_count*0.2)))
    
    if target.chara.id == "noelle" then
        local kris_exist = Game.battle:getPartyBattler("kris")
        if kris_exist then
           return "* You command Noelle to Proceed. Kris almost swung their sword at Vessel. both attack stat increased by "..number*1.5
        else
        return "* You command Noelle to Proceed.\nNoelle's Attack increased by "..number*1.5
        end
   
    elseif target.chara.id == "kris" then
        return "* You command Kris to Proceed. Kris stares daggers at the Vessel.\nAttack increased by "..number*2
    else
    return "* "..user.chara:getName().." "..self:getCastName().."S "..target.chara:getName().." to attack!\n"..target.chara:getName().." Attack increased by "..number.."!"
    end
end


function spell:onCast(user, target)
    local health = target.chara:getStat("health")
    local heal_amount = 0
    if target.chara:getHealth() <= 0 then
        
         heal_amount = math.abs(health * 1.15) + (66 + user.chara:getStat("magic") * 6)
    else
         heal_amount = math.abs(66 + user.chara:getStat("magic") * 10)
    end

    local _, yellowhat_count = user.chara:checkArmor("yellowhat")
    local attack_amount = math.ceil(user.chara:getStat("attack")/ 2) * (1+(yellowhat_count*0.2))

    local victim = target.chara.id

    if victim =="kris" then
        attack_amount = attack_amount * 1.5

    elseif victim == "noelle" then
        attack_amount = attack_amount * 1.5
        local kris_exist = Game.battle:getPartyBattler("kris")
        if kris_exist then
            kris_exist.chara:addStatBuff("attack",math.ceil(attack_amount), nil, 3)
            kris_exist:statusMessage("msg", "attack", {1,0,0})
            end

            end


    target.chara:addStatBuff("attack",math.ceil(attack_amount), nil, 3)
    target:statusMessage("msg", "attack", {1,0,0})
    target:heal(heal_amount, user)

end

return spell
