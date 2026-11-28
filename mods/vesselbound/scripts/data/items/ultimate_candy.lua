
local item, super = Class(HealItem, "ultimate_candy")

function item:init()
    super.init(self)


    self.name = "UltimatCandy"

    self.use_name = "ULTIMATE CANDY"


    self.type = "item"

    self.icon = nil


    self.effect = "Best\nhealing"

    self.shop = "Perfection"

    self.description = "Sparkles with perfection.\nMust be shared with everyone. +??HP"


    self.heal_amount = 1


    self.price = 100

    self.can_sell = true


    self.target = "party"

    self.usable_in = "all"

    self.result_item = nil

    self.instant = false


    self.bonuses = {}

    self.bonus_name = nil
    self.bonus_icon = nil


    self.can_equip = {}


    self.reactions = {
        susie = "Hey! It's hollow inside!",
        ralsei = "I like the texture!",
        noelle = "That was underwhelming...",
    }
end

return item
