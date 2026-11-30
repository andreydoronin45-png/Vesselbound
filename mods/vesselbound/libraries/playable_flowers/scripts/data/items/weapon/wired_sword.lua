local item, super = Class(Item, "wired_sword")

function item:init()
    super.init(self)

    
    self.name = "Wired Sword"
    
    self.use_name = nil

    
    self.type = "weapon"
    self.icon = "ui/menu/icon/sword"
    
    self.bonuses = {
        attack  = 4,
        defense = 0,
    }

    self.bonus_name = "TP SAVE"
    self.bonus_icon = "ui/menu/icon/magic"

    self.can_equip = {vessel = true}

    
    self.effect = ""
    
    self.shop = "Sword with weird properities"
    
    self.description = "A sword with green wires woven around it.\nSAVING also keeps track of current TP"
    
    self.check = "It's useless?"

    
    self.price = 1000
    
    self.can_sell = false

    self.reactions = {
        susie = "no?",
        ralsei = "....",
        noelle = "..",
    }

end

return item