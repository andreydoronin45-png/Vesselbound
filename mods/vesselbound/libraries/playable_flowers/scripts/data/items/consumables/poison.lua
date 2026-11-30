
local item, super = Class(HealItem, "poison")

function item:init()
    super.init(self)

    
    self.name = "Poison"
    
    self.use_name = "Poison"

    
    self.type = "item"
    
    self.icon = nil

    
    self.effect = "worst\nhealing"
    
    self.shop = "unperfection"
    
    self.description = "Sparkles with unperfection.\nMust be shared with everyone. -??HP"

    
    self.heal_amount = -500

    
    self.price = 10
    
    self.can_sell = true

    
    self.target = "ally"
    
    self.usable_in = "all"
    
    self.result_item = "poison"
    
    self.instant = false

    
    self.bonuses = {}
    
    self.bonus_name = nil
    self.bonus_icon = nil

    
    self.can_equip = {}

    
    self.reactions = {
        susie = "Hey! It's hollow inside!",
        ralsei = "I like the texture!",
        noelle = "That was underwhelming...",
    }
end

return item
