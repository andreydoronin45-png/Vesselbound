local spell, super = Class(Spell, "pay_time")

function spell:init()
    super.init(self)
    -- Display name
    self.name = "Pay Time"
    -- Name displayed when cast (optional)
    self.cast_name = nil

    self.effect = "debt:"
    self.select_anim = "battle/spell_ultready"
    self.cast_anim = "battle/spell_ultready"
    -- Menu description
    self.description = "Deal damage based on the debt amount you are owed, damage bonus depends on attack "

    -- TP cost
    self.cost = 40

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "enemy"

    -- Tags that apply to this spell
    self.tags = {"damage", "debt"}
end


function spell:getCastMessage(user, target)
    return "* "..user.chara:getName().." casts "..self:getCastName()
end

function spell:getBattleDescription()
    if Game.battle.debt_counter == nil then
        Game.battle.debt_counter = 0
    end
    if Game.battle.debt_counter >0 then
        self.usable = true
        print("check")
        super.getBattleDescription(self)
    end

    self.effect = "debt:\n"..Game.battle.debt_counter
    return self.effect
end


function spell:onCast(user, target)
    local _, yellowhat_count = user.chara:checkArmor("yellowhat")
    local damage = math.ceil((Game.battle.debt_counter * (1 + user.chara:getStat("attack") * 0.15)) * (1+ (yellowhat_count* 0.2))) - (target.defense * 3)
    if user.chara:checkWeapon("grill_pan") then
        damage = math.ceil(damage * 1.50)
    end
    --
    user:setAnimation("battle/spell_ultpause")
    Game.battle.music:pause()
    --
    Game.battle.timer:script(function(wait)
    --addsound
    wait(1.3)
    user:setAnimation("battle/spell_ult")
    wait(0.3)
    Assets.playSound("snd_big_pan_hit")
    target:hurt(damage, user)
    Game.battle.debt_counter = 0
    wait(0.5)
    Game.battle:finishActionBy(user)
    Game.battle.music:resume()
    end)

    return false
end

return spell