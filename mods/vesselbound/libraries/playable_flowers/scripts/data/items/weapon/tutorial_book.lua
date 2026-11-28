local item, super = Class(Item, "tutorial_book")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Tutorial Book "

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/book"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "a dusty book, a summative version of ralsei's booklet"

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
        attack = 0,
        defense = -1,
        magic = 6,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = nil
    self.bonus_icon = nil

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        seth = true
    }

    -- Character reactions
    self.reactions = {
        susie = "I am not reading that",
        ralsei = "H-how did you find this?",
        berdly = "attacking with books? how barbaric",
        noelle = "Tutorial? like the old game booklets?",
        seth =  "They say dusty books mean great secrets!",
        orange = "It's too dusty!",
    }
end

return item
