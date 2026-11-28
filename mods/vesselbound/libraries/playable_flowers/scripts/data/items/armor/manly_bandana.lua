local item, super = Class(Item, "manly_bandana")

function item:init()
    super.init(self)

    -- Display name
    self.name = "Manly Bandana"

    -- Item type (item, key, weapon, armor)
    self.type = "armor"
    -- Item icon (for equipment)
    self.icon = "ui/menu/icon/armor"

    -- Battle description
    self.effect = ""
    -- Shop description
    self.shop = ""
    -- Menu description
    self.description = "It has abs drawn on it. Start battles with 20TP"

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
        attack = 2,
        magic = 2,
    }
    -- Bonus name and icon (displayed in equip menu)
    self.bonus_name = "+20 TP"
    self.bonus_icon = "ui/menu/icon/up"

    -- Equippable characters (default true for armors, false for weapons)
    --self.can_equip = {orange = true}

    -- Character reactions
    self.reactions = {
        susie = "Hell yeah!",
        ralsei = "Do i look tough?",
        berdly = "Ladies, beware",
        seth =  "..I look ridiculous",
        orange = "I have abs like humans now!",
        aqua = {
            aqua = "Hehe..does it mean i get bigger knifes?",
            seth = "No"}

    }
end

return item
