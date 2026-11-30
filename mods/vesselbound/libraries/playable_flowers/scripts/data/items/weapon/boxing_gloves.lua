local item, super = Class(Item, "boxing_gloves")

function item:init()
    super.init(self)

    
    self.name = "Boxing Gloves"

    
    self.type = "weapon"
     self.bolt_speed = 8
    self.bolt_count = 4
    
    self.multibolt_variance = {100,50,50,50}
    self.bolt_offset = 10
    
    self.icon = "ui/menu/icon/glove"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "A light weight gloves with thin padding. \nPerfect for punching bullies away"

    
    self.price = 30
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 11,
    }
    
    self.bonus_name = nil
    self.bonus_icon = nil

    
    self.can_equip = {
        orange = true
    }

    
    self.reactions = {
        susie = "Does not fit",
        ralsei = "Its..uncomfortable",
        berdly = "Fists? why when i have this",
        seth =  "Punching?? i am not a boxer",
        orange = "Blue wrote my name on it!",
        aqua = "I can't hold my knife!"
    }
end

return item
