local item, super = Class(Item, "toy_knife")

function item:init()
    super.init(self)

    
    self.name = "Toy Knife"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/knife"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "Made of plastic, a rarity nowadays\nReduces soul graze cooldown by 15%"

    
    self.price = 150
    
    self.can_sell = false

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 4,
        defense = 0
    }
    
    self.bonus_name = "Graze CD"
    self.bonus_icon = "ui/menu/icon/down"

    
    self.can_equip = {
       aqua = true
    }

    
    self.reactions = {
        susie = "Too small. not even Kris-size.",
        ralsei = "Umm, I might hurt myself...",
        noelle = "That's, um, nostalgic.",
        orange ="My fists beats any blade!",
        aqua = "Uuu.. i remember this!",
    }
end



return item
