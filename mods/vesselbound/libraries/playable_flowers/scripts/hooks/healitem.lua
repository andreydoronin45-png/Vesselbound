-- burnt pan logic
---@class HealItem : Object
---@field burnt_pan_fraction number
local HealItem, super = HookSystem.hookScript(HealItem)

function HealItem:init(...)
    self.burnt_pan_fraction = 0.33
    super.init(self,...)
end


local function isBurntPanEquipped(chara) --check if character has equipped burnt pan (its Green)
    local weapon = chara:getWeapon()
    return weapon and weapon.id == "burnt_pan"
end

function HealItem:onWorldUse(target)
    local shared_amount
    if self:getTarget() == "ally" and isBurntPanEquipped(target) then
        shared_amount = math.floor(self:getWorldHealAmount(target.id) * self.burnt_pan_fraction)
    end
    local used = super.onWorldUse(self, target) 
    if used and shared_amount and shared_amount > 0 then
        for _, chara in ipairs(Game.party) do
            if not isBurntPanEquipped(chara) then
                Game.world:heal(chara, shared_amount)

            end
        end
    end
    return used
end


---
function HealItem:onBattleUse(user, target)
    local shared_amount
    if self:getTarget() == "ally" and isBurntPanEquipped(target.chara) then
        local amount = self:getBattleHealAmountModified(target.chara.id, user.chara, target.chara)
        shared_amount = math.floor(amount * self.burnt_pan_fraction)
    end

    super.onBattleUse(self, user, target)
    if shared_amount and shared_amount > 0 then
        for _, battler in ipairs(Game.battle.party) do
            if not isBurntPanEquipped(battler.chara) then
                battler:heal(shared_amount)
            end
        end
    end
end

return HealItem