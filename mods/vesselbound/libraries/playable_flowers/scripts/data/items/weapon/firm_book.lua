local item, super = Class(Item, "firm_book")

function item:init()
    super.init(self)

    
    self.name = "Firm Book"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/book"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "A book with a firm cover, perfect to slam heads with"

    
    self.price = 30
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 4,
        defense = 4,
    }
    
    self.bonus_name = nil
    self.bonus_icon = nil

    
    self.can_equip = {
        seth = true
    }

    
    self.reactions = {
        susie = "I am not reading that",
        ralsei = "umm. books are better for reading",
        berdly = "attacking with books? how barbaric",
        noelle = "that reminds me, our project...",
        seth =  "nothing beats the original!",
        orange = "Books are for nerds!",
        aqua = "Uuu..too heavy.."
    }
end

return item
