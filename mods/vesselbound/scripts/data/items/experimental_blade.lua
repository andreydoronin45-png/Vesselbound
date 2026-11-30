local item, super = Class(Item, "experimental_blade")
function item:init()
    super.init(self)
    self.name = "Exp. Blade"
    self.type = "weapon"
    self.icon = "ui/menu/icon/sword"
    self.effect = "An unfinished masterpiece that strikes without force."
    self.shop = "An unfinished masterpiece that strikes without force."
    self.description = "An unfinished masterpiece that\nstrikes without force."
    self.check = "Experimental Blade"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {attack = -4}
    self.reactions = {
        susie = "It's not even done yet!",
        ralsei = "Perhaps someone could finish it?",
    }
    self.bonus_name = "Unfinished"
    self.bonus_icon = "ui/menu/icon/down"
    self.can_equip = {vessel = true}
end
return item
