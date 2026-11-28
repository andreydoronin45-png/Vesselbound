local item, super = Class(Item, "red_sword")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Red Sword"
    -- Name displayed when used in battle (optional)
    self.use_name = nil

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    self.icon = "ui/menu/icon/sword"
    -- Equip bonuses (for weapons and armor)
    self.bonuses = {
        attack  = 8,
        defense = 0,
    }


    self.can_equip = {vessel = true}

    -- Battle description
    self.effect = "A dark sword with a red edges, it stares back at you."
    -- Shop description
    self.shop = "Sword with weird properities"
    -- Menu description
    self.description = "A dark sword with a red edges, it stares back at you"
    -- Light world check text
    self.check = "It's useless"

    -- Default shop price (sell price is halved)
    self.price = 100
    -- Whether the item can be sold
    self.can_sell = false

    self.reactions = {
        susie = "no?",
        ralsei = "....",
        noelle = "..",
    }

end

return item