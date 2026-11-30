local item, super = Class(Item, "gildedrose2")

function item:init()
    super.init(self)

    
    self.name = "GildedRose 2"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/ring"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "A ring with a rose motif. Any thorns are\npointed outwards so you don't hurt yourself."

    
    self.price = 1111
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        health = 100,
        attack = 4,
        magic = 12
    }
    
    self.bonus_name = nil
    self.bonus_icon = nil

    
    self.can_equip = {
        noelle = true
    }

    
    self.reactions = {
        susie = "Damn, if only it fit!",
        ralsei = "Noelle... could equip this.",
        noelle = "Wow! Something I actually want to wear?"
    }
end

return item
