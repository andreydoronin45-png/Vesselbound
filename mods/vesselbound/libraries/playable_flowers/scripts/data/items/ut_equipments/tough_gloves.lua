local item, super = Class(Item, "tough_gloves")

function item:init()
    super.init(self)

    
    self.name = "Tough Glove"
    self.bolt_speed = 8
    self.bolt_count = 4
    
    self.multibolt_variance = {100,50,50,50}
    self.bolt_offset = 10

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/glove"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "A worn pink leather glove..\nwait it is orange? gain 10TP each turn"

    
    self.price = 150
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 4,
        defense = 2,
    }
    
    self.bonus_name = "TP passive"
    self.bonus_icon = "ui/menu/icon/up"

    
    self.can_equip = {
        orange = true
    }

    
    self.reactions = {
        susie = "Does not fit",
        ralsei = "Its..uncomfortable",
        berdly = "Fists? why when i have this",
        seth =  "Punching?? i am not a boxer",
        orange = "Woah, are those battle marks??",
        aqua = "Uuu..so dirty!"
    }
end

return item
