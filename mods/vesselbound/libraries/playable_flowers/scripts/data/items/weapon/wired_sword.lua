local item, super = Class(Item, "wired_sword")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Wired Sword"
    -- Name displayed when used in battle (optional)
    self.use_name = nil

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    self.icon = "ui/menu/icon/sword"
    -- Equip bonuses (for weapons and armor)
    self.bonuses = {
        attack  = 4,
        defense = 0,
    }

    self.bonus_name = "TP SAVE"
    self.bonus_icon = "ui/menu/icon/magic"

    self.can_equip = {vessel = true}

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = "Sword with weird properities"
    -- Menu description
    self.description = "A sword with green wires woven around it.\nSAVING also keeps track of current TP"
    -- Light world check text
    self.check = "It's useless?"

    -- Default shop price (sell price is halved)
    self.price = 1000
    -- Whether the item can be sold
    self.can_sell = false

    self.reactions = {
        susie = "no?",
        ralsei = "....",
        noelle = "..",
    }

end

return item