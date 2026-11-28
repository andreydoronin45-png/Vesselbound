local item, super = Class(Item, "frying_pan")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Frying Pan"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/pan"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "Surprisingly heavier than it looks"

    -- Default shop price (sell price is halved)
    self.price = 30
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
        defense = 2,
        magic = 6
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = nil
    self.bonus_icon = nil

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        green = true
    }

    -- Character reactions
    self.reactions = {
        susie = "Green is gonna put you in debt for that",
        ralsei = "You want me to cook something?",
        berdly = "Pans? your humor is dry..",
        seth =  "a pan?? do i look like a chief?",
        orange = "too heavy!",
        Aqua =  "Uuu..too heavy"
    }
end

return item
