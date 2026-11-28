local item, super = Class(Item, "tough_gloves")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Tough Glove"
    self.bolt_speed = 8
    self.bolt_count = 4
    --self.bolt_acceleration = 1
    self.multibolt_variance = {100,50,50,50}
    self.bolt_offset = 10

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/glove"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "A worn pink leather glove..\nwait it is orange? gain 10TP each turn"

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
        attack = 4,
        defense = 2,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "TP passive"
    self.bonus_icon = "ui/menu/icon/up"

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        orange = true
    }

    -- Character reactions
    self.reactions = {
        susie = "Does not fit",
        ralsei = "Its..uncomfortable",
        berdly = "Fists? why when i have this",
        seth =  "Punching?? i am not a boxer",
        orange = "Woah, are those battle marks??",
        aqua = "Uuu..so dirty!"
    }
end

return item
