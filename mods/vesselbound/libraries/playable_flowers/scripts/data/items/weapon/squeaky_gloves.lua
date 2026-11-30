local item, super = Class(Item, "squeaky gloves")

function item:init()
    super.init(self)

    
    self.name = "S.gloves"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/glove"
     self.bolt_speed = 8
    self.bolt_count = 4
    
    self.multibolt_variance = {100,50,50,50}
    self.bolt_offset = 10

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "Soft gloves that emits a squeaky noise \non impact. Crits are easier to hit"

    
    self.price = 15
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = -1,
        defense = 3,
    }
    
    self.bonus_name = "Critical"
    self.bonus_icon = "ui/menu/icon/up"
    
    self.can_equip = {
        orange = true
    }

    
    self.reactions = {
        susie = "Does not fit",
        ralsei = "..i have my own mittens",
        berdly = "No.",
        noelle = "Is this a prank?",
        seth =  "these sounds are obnoxious",
        orange = "it is my first ever gloves!",
        aqua = "Hehe.. squeaks"
    }
end

function item:getAttackCritBoxSize(battler)
    return 2.5
end

return item
