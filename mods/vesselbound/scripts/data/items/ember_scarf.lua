local item, super = Class(Item, "ember_scarf")

function item:init()
    super.init(self)
    self.name = "Ember Scarf"
    self.type = "weapon"
    self.icon = "ui/menu/icon/scarf"
    self.effect = "FireShock +4% per use (max +30%). Burn: 25% damage after wave."
    self.shop = "Scarf woven with Searing embers"
    self.description = "Scarf woven with Searing embers"
    self.check = "Ember Scarf"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {attack = 2, magic = 8}
    self.bonus_name = "FireShock+Burn"
    self.bonus_icon = "ui/menu/icon/up"
    self.reactions = {
        susie = "HEY! It burns!",
        ralsei = "...",
    }
    self.can_equip = {ralsei = true}
end

return item
