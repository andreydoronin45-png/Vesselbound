local item, super = Class(Item, "squeaky gloves")

function item:init()
    super.init(self)

    -- Display name
    self.name = "S.gloves"

    -- Item type (item, key, weapon, armor)
    self.type = "weapon"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/glove"
     self.bolt_speed = 8
    self.bolt_count = 4
    --self.bolt_acceleration = 1
    self.multibolt_variance = {100,50,50,50}
    self.bolt_offset = 10

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "Soft gloves that emits a squeaky noise \non impact. Crits are easier to hit"

    -- Default shop price (sell price is halved)
    self.price = 15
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
        attack = -1,
        defense = 3,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "Critical"
    self.bonus_icon = "ui/menu/icon/up"
    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        orange = true
    }

    -- Character reactions
    self.reactions = {
        susie = "Does not fit",
        ralsei = "..i have my own mittens",
        berdly = "No.",
        noelle = "Is this a prank?",
        seth =  "these sounds are obnoxious",
        orange = "it is my first ever gloves!",
        aqua = "Hehe.. squeaks"
    }
end

function item:getAttackCritBoxSize(battler)
    return 2.5
end

return item
