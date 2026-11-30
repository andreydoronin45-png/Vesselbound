local item, super = Class(Item, "sickle_whip")
function item:init()
    super.init(self)
    self.name = "Sickle Whip"
    self.type = "weapon"
    self.icon = "ui/menu/icon/scarf"
    self.effect = "A meat hook put to good use."
    self.shop = "A meat hook put to good use."
    self.description = "A meat hook put to good use."
    self.check = "Sickle Whip"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {attack = 12, magic = -2}
    self.reactions = {
        susie = "I'm tempted... Nah, too small",
        ralsei = "Oh! I hope I don't snag it.",
    }
    self.bonus_name = "ATK+/MAG-"
    self.bonus_icon = "ui/menu/icon/up"
    self.can_equip = {ralsei = true}
end
return item
