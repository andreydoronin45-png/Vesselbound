local item, super = Class(Item, "suture_scarf")
function item:init()
    super.init(self)
    self.name = "Suture Scarf"
    self.type = "weapon"
    self.icon = "ui/menu/icon/scarf"
    self.effect = "A scarf held together by stitches. It feels strangely warm."
    self.shop = "A scarf held together by stitches. It feels strangely warm."
    self.description = "A scarf held together by stitches.\nIt feels strangely warm."
    self.check = "Suture Scarf"
    self.price = 0
    self.can_sell = true
    self.target = "none"
    self.usable_in = "all"
    self.bonuses = {attack = 5, magic = 8}
    self.reactions = {
        susie = "I'm tempted... Too small though.",
        ralsei = "It feels warm. Thank you!",
    }
    self.can_equip = {ralsei = true}
end
return item
