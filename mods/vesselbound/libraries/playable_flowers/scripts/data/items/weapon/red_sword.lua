local item, super = Class(Item, "red_sword")

function item:init()
    super.init(self)

    
    self.name = "Red Sword"
    
    self.use_name = nil

    
    self.type = "weapon"
    self.icon = "ui/menu/icon/sword"
    
    self.bonuses = {
        attack  = 8,
        defense = 0,
    }


    self.can_equip = {vessel = true}

    
    self.effect = "A dark sword with a red edges, it stares back at you."
    
    self.shop = "Sword with weird properities"
    
    self.description = "A dark sword with a red edges, it stares back at you"
    
    self.check = "It's useless"

    
    self.price = 100
    
    self.can_sell = false

    self.reactions = {
        susie = "no?",
        ralsei = "....",
        noelle = "..",
    }

end

return item