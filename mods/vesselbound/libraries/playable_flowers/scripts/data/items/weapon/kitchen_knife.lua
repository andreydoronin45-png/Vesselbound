local item, super = Class(Item, "kitchen_knife")

function item:init()
    super.init(self)

    
    self.name = "Kitchen Knife"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/knife"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "A sharp compact blade. Every troubled child favorite weapon"

    
    self.price = 30
    
    self.can_sell = false

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 6,
        defense = 6
    }
    
    self.bonus_name = nil
    self.bonus_icon = nil

    
    self.can_equip = {
       aqua = true
    }

    
    self.reactions = {
        susie = "Too small. not even Kris-size.",
        ralsei = "Umm, I might hurt myself...",
        noelle = "That's, um, nostalgic.",
        seth = "do not give Aqua this!",
        orange ="My fists beats any blade!",
        aqua = "Heehe. am i now part of the club?",
    }
end



return item
