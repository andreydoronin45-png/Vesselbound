local item, super = Class(Item, "torn_notebook")

function item:init()
    super.init(self)

    
    self.name = "Torn Notebook "

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/book"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "Contains illegible scrawls. have you seen this before? Knowledge now heals a slight amount"

    
    self.price = 150
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 1,
        magic = 3,
    }
    
    self.bonus_name = "Knowledge Heals"
    self.bonus_icon = "ui/menu/icon/magic"

    
    self.can_equip = {
        seth = true
    }

    
    self.reactions = {
        susie = "I am not reading that.",
        ralsei = "I can't heal books..",
        berdly = "Attacking with books? how barbaric",
        noelle = "Someone held this tightly for long..",
        seth =  "..(Why am i recognizing the handwriting?)",
        orange = "This looks like Seth's handwriting",
        aqua = "is this Seth's book?"
    }
end

return item
