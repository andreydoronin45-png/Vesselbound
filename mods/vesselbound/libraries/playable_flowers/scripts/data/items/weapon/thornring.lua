local item, super = Class(Item, "thornring")

function item:init()
    super.init(self)

    
    self.name = "ThornRing"

    
    self.type = "weapon"
    
    self.icon = "ui/menu/icon/ring"

    
    self.effect = ""
    
    self.shop = ""
    
    self.description = "Wearer takes damage from pain\nReduces the TP cost of ice spells"

    
    self.price = 0
    
    self.can_sell = false

    
    self.target = "none"
    
    self.usable_in = "all"
    
    self.result_item = nil
    
    self.instant = false

    
    self.bonuses = {
        attack = 14,
        magic  = 12,
    }
    
    self.bonus_name = "Trance"
    self.bonus_icon = "ui/menu/icon/ring"

    
    self.can_equip = {
        noelle = true,
    }

    
    self.reactions = {
        susie = "A torture device?",
        ralsei = "...",
    }
end

function item:onBattleUpdate(battler)
    if battler.connected then
        return
    end
    
    battler.thorn_ring_timer = (battler.thorn_ring_timer or 0) + DTMULT

    if battler.thorn_ring_timer >= 6 then
        battler.thorn_ring_timer = battler.thorn_ring_timer - 6

        if battler.chara:getHealth() > MathUtils.round(battler.chara:getStat("health") / 3) then
            battler.chara:setHealth(battler.chara:getHealth() - 1)
        end
    end
end

return item
