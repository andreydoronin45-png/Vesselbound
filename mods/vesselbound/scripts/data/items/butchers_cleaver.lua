local item, super = Class(Item, "butchers_cleaver")
function item:init()
    super.init(self)
    self.name = "ButchCleaver"
    self.type = "weapon"
    self.icon = "ui/menu/icon/axe"
    self.effect = "A heavy cleaver. Smells faintly of onions."
    self.shop = "A heavy cleaver. Smells faintly of onions."
    self.description = "A heavy cleaver. Smells faintly of onions."
    self.check = "Butcher's Cleaver"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {attack = 13}
    self.reactions = {
        susie = "Heh. NOW we're talking.",
        ralsei = "I... prefer scarves.",
    }
    self.can_equip = {susie = true}
end
return item
