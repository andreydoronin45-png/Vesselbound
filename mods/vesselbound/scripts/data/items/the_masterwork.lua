local item, super = Class(Item, "the_masterwork")
function item:init()
    super.init(self)
    self.name = "The Masterwork"
    self.type = "weapon"
    self.icon = "ui/menu/icon/sword"
    self.effect = "A fully realized dream, strikes like no other."
    self.shop = "A fully realized dream, strikes like no other."
    self.description = "A fully realized dream,\nstrikes like no other."
    self.check = "The Masterwork"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {attack = 14, defense = 3}
    self.reactions = {
        susie = "Okay, that's pretty cool.",
        ralsei = "Someone put a lot of care into this.",
    }
    self.can_equip = {vessel = true}
end
return item
