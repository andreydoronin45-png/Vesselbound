local item, super = Class(HealItem, "kebabs")
function item:init()
    super.init(self)
    self.name = "Kebabs"
    self.use_name = "KEBABS"
    self.type = "item"
    self.effect = "120 HP\n20-35 TP"
    self.shop = ""
    self.description = "Grilled meat on a stick.\nYou don't recognize the cuts."
    self.heal_amount = 120
    self.target = "ally"
    self.usable_in = "all"
    self.price = 0
    self.can_sell = true
    self.instant = false
    self.bonuses = {}
    self.can_equip = {}
    self.reactions = {
        susie = "Mmm... raw!",
        ralsei = "I wonder what kind of meat this is...",
    }
end


function item:onBattleUse(user, target)
    super.onBattleUse(self, user, target)
    Game:giveTension(love.math.random(20, 35))
end
return item
