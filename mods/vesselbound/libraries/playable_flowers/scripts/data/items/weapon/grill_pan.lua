local item, super = Class(Item, "grill_pan")

function item:init()
    super.init(self)

    
    self.name = "Grilling Pan"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/pan"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "A sturdy object with a prominent dent. Payback deals 50% more damage"

    
    self.price = 30
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 9

    }
    
    self.bonus_name = "payback 50%"
    self.bonus_icon = "ui/menu/icon/up"

    
    self.can_equip = {
        green = true
    }

    
    self.reactions = {
        susie = "Is that Flowery's face??",
        ralsei = "..Maybe i should keep it",
        berdly = "Pans? your humor is dry..",
        noelle = "Someone took the hit with a smile",
        seth =  "Keep that away from me!",
        orange = "Woah.. did Flowery signed it with his face?",
        Aqua = "Hehehe, that was so fun!"
    }
end

return item
