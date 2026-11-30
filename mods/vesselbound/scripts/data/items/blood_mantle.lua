local item, super = Class(Item, "blood_mantle")
function item:init()
    super.init(self)
    self.name = "Blood Mantle"
    self.type = "armor"
    self.icon = "ui/menu/icon/armor"
    self.effect = "A bloodstained mantle. Gain 5% ATK for each 20% HP lost."
    self.shop = "A bloodstained mantle. Gain 5% ATK for each 20% HP lost."
    self.description = "A bloodstained mantle.\nThe weaker you are, the harder you hit."
    self.check = "Blood Mantle"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {defense = 9, attack = 3}
    self.reactions = {
        susie = "Heh. A little danger never hurt.",
        ralsei = "Let's be careful wearing this...",
    }
    self.bonus_name = "Low HP ATK+"
    self.bonus_icon = "ui/menu/icon/up"
    self.can_equip = {}
end




function item:getStatBonuses(character)
    local bonuses = {attack = 3, defense = 9}
    if not character then
        return bonuses
    end

    
    local max_hp = character:getBaseStat("health") + character:getStatBuff("health")
    for _, equipped in ipairs(character:getEquipment()) do
        if equipped ~= self then
            max_hp = max_hp + (equipped:getStatBonus("health", character) or 0)
        end
    end
    max_hp = math.max(1, max_hp)
    local hp = math.max(0, math.min(max_hp, character:getHealth()))
    local tiers = math.min(5, math.floor(((max_hp - hp) / max_hp) * 5 + 0.000001))
    if tiers == 0 then
        return bonuses
    end

    local attack = character:getBaseStat("attack") + character:getStatBuff("attack") + 3
    for _, equipped in ipairs(character:getEquipment()) do
        if equipped ~= self then
            attack = attack + (equipped:getStatBonus("attack", character) or 0)
        end
    end
    bonuses.attack = 3 + math.floor(attack * tiers * 0.05 + 0.5)
    return bonuses
end
return item
