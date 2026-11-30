local item, super = Class(Item, "frying_pan")

function item:init()
    super.init(self)

    
    self.name = "Frying Pan"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/pan"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "Surprisingly heavier than it looks"

    
    self.price = 30
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        defense = 2,
        magic = 6
    }
    
    self.bonus_name = nil
    self.bonus_icon = nil

    
    self.can_equip = {
        green = true
    }

    
    self.reactions = {
        susie = "Green is gonna put you in debt for that",
        ralsei = "You want me to cook something?",
        berdly = "Pans? your humor is dry..",
        seth =  "a pan?? do i look like a chief?",
        orange = "too heavy!",
        Aqua =  "Uuu..too heavy"
    }
end

return item
