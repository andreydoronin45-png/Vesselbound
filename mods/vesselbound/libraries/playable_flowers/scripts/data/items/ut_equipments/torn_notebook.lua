local item, super = Class(Item, "torn_notebook")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Torn Notebook "

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/book"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "Contains illegible scrawls. have you seen this before? Knowledge now heals a slight amount"

    -- Default shop price (sell price is halved)
    self.price = 150
    -- Whether the item can be sold
    self.can_sell = true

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
        attack = 1,
        magic = 3,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "Knowledge Heals"
    self.bonus_icon = "ui/menu/icon/magic"

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        seth = true
    }

    -- Character reactions
    self.reactions = {
        susie = "I am not reading that.",
        ralsei = "I can't heal books..",
        berdly = "Attacking with books? how barbaric",
        noelle = "Someone held this tightly for long..",
        seth =  "..(Why am i recognizing the handwriting?)",
        orange = "This looks like Seth's handwriting",
        aqua = "is this Seth's book?"
    }
end

return item
