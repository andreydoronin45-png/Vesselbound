local item, super = Class(Item, "aquaknife")

function item:init()
    super.init(self)

    
    self.name = "AquaKnife"
    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/knife"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "A mischievous blade. Attacks with this\nweapon are easier to make critical."

    
    self.price = 0
    
    self.can_sell = false

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 10,
        defense = 2
    }
    
    self.bonus_name = "Critical"
    self.bonus_icon = "ui/menu/icon/up"

    
    self.can_equip = {
        kris = true,
        aqua = true
    }

    
    self.reactions = {
        susie = "Too small. Kris-size.",
        ralsei = "Umm, I might hurt myself...",
        noelle = "That's, um, nostalgic.",
        seth = "this is Aqua's knife.",
        orange ="My fists beats any blade!",
        aqua = "Hehe.. fun time!",
    }
end

function item:convertToLightEquip(chara)
    return "light/petal"
end

function item:getAttackCritBoxSize(battler)
    return 2
end

return item
