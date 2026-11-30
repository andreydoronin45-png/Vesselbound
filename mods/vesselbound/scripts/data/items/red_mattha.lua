local item, super = Class(HealItem, "red_mattha")
function item:init()
    super.init(self)
    self.name = "Red Mattha"
    self.use_name = "RED MATTHA"
    self.type = "item"
    self.effect = "50 HP\n55 TP"
    self.shop = ""
    self.description = "A refreshing red drink.\nRich in iron."
    self.heal_amount = 50
    self.target = "ally"
    self.usable_in = "all"
    self.price = 0
    self.can_sell = true
    self.instant = false
    self.bonuses = {}
    self.can_equip = {}
    self.reactions = {
        susie = "Hmm... familiar.",
        ralsei = "It tastes a little strange...",
    }
end


function item:onBattleUse(user, target)
    super.onBattleUse(self, user, target)
    Game:giveTension(55)
end
return item
