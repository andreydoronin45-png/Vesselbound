local item, super = Class(HealItem, "sliders")
function item:init()
    super.init(self)
    self.name = "Sliders"
    self.use_name = "SLIDERS"
    self.type = "item"
    self.effect = "Heals team\n140 HP"
    self.shop = ""
    self.description = "Three little burgers.\nThe meat is suspiciously tender."
    self.heal_amount = 140
    self.target = "party"
    self.usable_in = "all"
    self.price = 0
    self.can_sell = true
    self.instant = false
    self.bonuses = {}
    self.can_equip = {}
    self.reactions = {
        susie = "Mmm, pretty good!",
        ralsei = "I...lliked it?",
    }
end
return item
