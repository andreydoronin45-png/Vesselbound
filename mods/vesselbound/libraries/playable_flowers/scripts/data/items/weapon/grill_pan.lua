local item, super = Class(Item, "grill_pan")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Grilling Pan"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/pan"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "A sturdy object with a prominent dent. Payback deals 50% more damage"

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
        attack = 9

    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "payback 50%"
    self.bonus_icon = "ui/menu/icon/up"

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        green = true
    }

    -- Character reactions
    self.reactions = {
        susie = "Is that Flowery's face??",
        ralsei = "..Maybe i should keep it",
        berdly = "Pans? your humor is dry..",
        noelle = "Someone took the hit with a smile",
        seth =  "Keep that away from me!",
        orange = "Woah.. did Flowery signed it with his face?",
        Aqua = "Hehehe, that was so fun!"
    }
end

return item
