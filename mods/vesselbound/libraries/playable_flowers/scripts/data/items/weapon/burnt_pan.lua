local item, super = Class(Item, "burnt_pan")

function item:init()
    super.init(self)

    
    self.name = "Burnt Pan"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/pan"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "A pan with scorch marks. consuming healing items also heal the party for 33% of their value"

    
    self.price = 150
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        defense = 6,
        magic = 2,
        attack = -1
    }
    
    self.bonus_name = "Sharing"
    self.bonus_icon = "ui/menu/icon/smile"

    
    self.can_equip = {
        green = true
    }

    
    self.reactions = {
        susie = "Green is gonna put me in debt for that",
        ralsei = "You want me to cook something?",
        berdly = "Pans? your humor is dry..",
        seth =  "A pan?? do i look like a chief?",
        orange = "Green would love this!",
        green = {
            seth = "..are they crying?",
            orange = "Green?..",
            aqua = "does Green knows another human?"},
    }
end

return item
