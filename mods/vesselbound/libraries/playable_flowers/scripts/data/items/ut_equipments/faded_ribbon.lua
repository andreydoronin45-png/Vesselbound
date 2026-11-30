local item, super = Class(Item, "faded_ribbon")

function item:init()
    super.init(self)

    
    self.name = "Faded Ribbon"

    
    self.type = "armor"
    
    self.icon = "ui/menu/icon/armor"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "If you're cuter, enemies won't hit you as hard\nIncreases soul speed by 12%"

    
    self.price = 150
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        defense = 4,
    }
    
    self.bonus_name = "Speed"
    self.bonus_icon = "ui/menu/icon/up"

    
    

    
    self.reactions = {
        susie = "hey this looks familiar",
        ralsei = "it looks.. old?",
        seth =  "..that looks like aqua's one",
        orange = "Tie it around my ear!",
        aqua = "Hehehe 2 red ribbons!. More fun!"
    }
end

return item
