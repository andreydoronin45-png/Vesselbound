local item, super = Class(Item, "kitchen_knife")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Kitchen Knife"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/knife"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "A sharp compact blade. Every troubled child favorite weapon"

    -- Default shop price (sell price is halved)
    self.price = 30
    -- Whether the item can be sold
    self.can_sell = false

    -- Consumable target mode (ally, party, enemy, enemies, or none)
    self.target = "none"
    -- Where this item can be used (world, battle, all, or none)
    self.usable_in = "all"
    -- Item this item will get turned into when consumed
    self.result_item = nil
    -- Will this item be instantly consumed in battles?
    self.instant = false

    -- Equip bonuses (for weapons and armor)
    self.bonuses = {
        attack = 6,
        defense = 6
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = nil
    self.bonus_icon = nil

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
       aqua = true
    }

    -- Character reactions
    self.reactions = {
        susie = "Too small. not even Kris-size.",
        ralsei = "Umm, I might hurt myself...",
        noelle = "That's, um, nostalgic.",
        seth = "do not give Aqua this!",
        orange ="My fists beats any blade!",
        aqua = "Heehe. am i now part of the club?",
    }
end



return item
