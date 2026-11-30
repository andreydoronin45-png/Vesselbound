local item, super = Class(Item, "baking_mittens")

function item:init()
    super.init(self)

    
    self.name = "B.Mittens"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/glove"
     self.bolt_speed = 8
    self.bolt_count = 4
    
    self.multibolt_variance = {100,50,50,50}
    self.bolt_offset = 10

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "Green's baking mittens. Provides great protection \nbut not great for punching"

    
    self.price = 50
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 0,
        defense = 7,
    }
    
    self.bonus_name = nil
    self.bonus_icon = nil

    
    self.can_equip = {
        orange = true
    }

    
    self.reactions = {
        susie = "Does not fit",
        ralsei = "..i have my own mittens",
        berdly = "cooking? i am an intillegent warrior",
        noelle = "Last time i made eggnogs, Kris replaced sugar with salt",
        seth =  "are those green's gloves?",
        orange = "Watch me Green!",
        aqua = "Uuu.. too big for me"
    }
end

return item
