local item, super = Class(Item, "burnt_pan")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Burnt Pan"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/pan"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "A pan with scorch marks. consuming healing items also heal the party for 33% of their value"

    -- Default shop price (sell price is halved)
    self.price = 300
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
        defense = 6,
        magic = 2,
        attack = -1
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "Sharing"
    self.bonus_icon = "ui/menu/icon/smile"

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        green = true
    }

    -- Character reactions
    self.reactions = {
        susie = "Green is gonna put me in debt for that",
        ralsei = "You want me to cook something?",
        berdly = "Pans? your humor is dry..",
        seth =  "A pan?? do i look like a chief?",
        orange = "Green would love this!",
        green = {
            seth = "..are they crying?",
            orange = "Green?..",
            aqua = "does Green knows another human?"},
    }
end

return item
