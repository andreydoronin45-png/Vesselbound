local item, super = Class(Item, "faded_ribbon")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Faded Ribbon"

    -- Item type (item, key, weapon, armor)
    self.type = "armor"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/armor"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "If you're cuter, enemies won't hit you as hard\nIncreases soul speed by 12%"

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
        defense = 4,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "Speed"
    self.bonus_icon = "ui/menu/icon/up"

    -- Equippable characters (default true for armors, false for weapons)
    --self.can_equip = {}

    -- Character reactions
    self.reactions = {
        susie = "hey this looks familiar",
        ralsei = "it looks.. old?",
        seth =  "..that looks like aqua's one",
        orange = "Tie it around my ear!",
        aqua = "Hehehe 2 red ribbons!. More fun!"
    }
end

return item
