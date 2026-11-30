local item, super = Class(Item, "bone_armor")
function item:init()
    super.init(self)
    self.name = "Bone Armor"
    self.type = "armor"
    self.icon = "ui/menu/icon/armor"
    self.effect = "Hard armor made from an unusually light material."
    self.shop = "Hard armor made from an unusually light material."
    self.description = "Hard armor made from an unusually light material."
    self.check = "Bone Armor"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {defense = 8, attack = 1}
    self.reactions = {
        susie = "Pretty sturdy.",
        ralsei = "It rattles when I move...",
    }
    self.can_equip = {}
end
return item
