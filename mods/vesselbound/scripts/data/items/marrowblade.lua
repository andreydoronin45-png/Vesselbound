local item, super = Class(Item, "marrowblade")
function item:init()
    super.init(self)
    self.name = "Marrowblade"
    self.type = "weapon"
    self.icon = "ui/menu/icon/sword"
    self.effect = "A serrated blade that cuts deeper than bone."
    self.shop = "A serrated blade that cuts deeper than bone."
    self.description = "A serrated blade that cuts deeper than bone."
    self.check = "Marrowblade"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {attack = 8}
    self.reactions = {
        susie = "Got any bigger ones?",
        ralsei = "Those teeth look sharp...",
    }
    self.can_equip = {vessel = true}
end
return item
