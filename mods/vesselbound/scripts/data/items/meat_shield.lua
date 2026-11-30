local item, super = Class(Item, "meat_shield")
function item:init()
    super.init(self)
    self.name = "Meat Shield"
    self.type = "armor"
    self.icon = "ui/menu/icon/armor"
    self.effect = "A shield made from processed meat."
    self.shop = "A shield made from processed meat."
    self.description = "A shield made from processed meat."
    self.check = "Meat Shield"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {defense = 7}
    self.reactions = {
        susie = "Can I eat this instead?",
        ralsei = "I... think it's protective?",
    }
    self.can_equip = {}
end
return item
