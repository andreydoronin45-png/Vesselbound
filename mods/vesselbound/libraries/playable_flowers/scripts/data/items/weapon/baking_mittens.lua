local item, super = Class(Item, "baking_mittens")

function item:init()
    super.init(self)

    -- Display name
    self.name = "B.Mittens"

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
    self.description = "Green's baking mittens. Provides great protection \nbut not great for punching"

    -- Default shop price (sell price is halved)
    self.price = 50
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
        defense = 7,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = nil
    self.bonus_icon = nil

    -- Equippable characters (default true for armors, false for weapons)
    self.can_equip = {
        orange = true
    }

    -- Character reactions
    self.reactions = {
        susie = "Does not fit",
        ralsei = "..i have my own mittens",
        berdly = "cooking? i am an intillegent warrior",
        noelle = "Last time i made eggnogs, Kris replaced sugar with salt",
        seth =  "are those green's gloves?",
        orange = "Watch me Green!",
        aqua = "Uuu.. too big for me"
    }
end

return item
