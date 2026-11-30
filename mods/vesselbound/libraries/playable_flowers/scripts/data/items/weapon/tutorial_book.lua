local item, super = Class(Item, "tutorial_book")

function item:init()
    super.init(self)

    
    self.name = "Tutorial Book "

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/book"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "a dusty book, a summative version of ralsei's booklet"

    
    self.price = 30
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 0,
        defense = -1,
        magic = 6,
    }
    
    self.bonus_name = nil
    self.bonus_icon = nil

    
    self.can_equip = {
        seth = true
    }

    
    self.reactions = {
        susie = "I am not reading that",
        ralsei = "H-how did you find this?",
        berdly = "attacking with books? how barbaric",
        noelle = "Tutorial? like the old game booklets?",
        seth =  "They say dusty books mean great secrets!",
        orange = "It's too dusty!",
    }
end

return item
