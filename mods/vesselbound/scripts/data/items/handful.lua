local item, super = Class(Item, "handful")
function item:init()
    super.init(self)
    self.name = "Handful"
    self.type = "armor"
    self.icon = "ui/menu/icon/armor"
    self.effect = "A crown of green hands. Leave you exposed."
    self.shop = "A crown of green hands. Leave you exposed."
    self.description = "A crown of green hands.\nLeave you exposed."
    self.check = "Handful"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {attack = 8, defense = -5}
    self.reactions = {
        susie = "Hands off my hair!",
        ralsei = "They keep waving at me...",
    }
    self.bonus_name = "ATK+/DEF-"
    self.bonus_icon = "ui/menu/icon/up"
    self.can_equip = {}
end
return item
