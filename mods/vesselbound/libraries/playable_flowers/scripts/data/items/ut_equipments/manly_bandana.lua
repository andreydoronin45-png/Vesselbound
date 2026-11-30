local item, super = Class(Item, "manly_bandana")

function item:init()
    super.init(self)

    
    self.name = "Manly Bandana"

    
    self.type = "armor"
    
    self.icon = "ui/menu/icon/armor"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "It has abs drawn on it. Start battles with 20TP"

    
    self.price = 150
    
    self.can_sell = true

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 2,
        magic = 2,
    }
    
    self.bonus_name = "+20 TP"
    self.bonus_icon = "ui/menu/icon/up"

    
    

    
    self.reactions = {
        susie = "Hell yeah!",
        ralsei = "Do i look tough?",
        berdly = "Ladies, beware",
        seth =  "..I look ridiculous",
        orange = "I have abs like humans now!",
        aqua = {
            aqua = "Hehe..does it mean i get bigger knifes?",
            seth = "No"}

    }
end

return item
