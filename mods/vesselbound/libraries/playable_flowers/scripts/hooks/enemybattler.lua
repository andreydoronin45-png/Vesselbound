local EnemyBattler, super = HookSystem.hookScript(EnemyBattler)


function EnemyBattler:init()
    super.init(self)

    self:registerActFor("aqua", "BakeCake", "Heal\nAll", {"aqua","green"}, 60)
    self:registerActFor("aqua", "ElectroKnife", "Jam\nKnife", {"aqua","seth"}, 40)
    self:registerActFor("aqua", "DoubleCut", "Knockout\nDamage", {"aqua","orange"}, 40)

    self:registerActFor("aqua", "Patience", "Patience\nSoul", {"aqua"}, 75)
end

function EnemyBattler:onAct(battler, name)
    
    if name == "BakeCake" then --got tired of attempts, brute forced it
    local user = Game.battle.party
    battler:setAnimation("team/baking")
    Game.battle:powerAct("bake_cake", battler, "green")

    elseif name == "ElectroKnife" then
    local user = Game.battle.party
    battler:setAnimation("team/nerd")
    Game.battle:powerAct("electro_knife", battler, "seth")
    
    elseif name == "DoubleCut" then
    local user = Game.battle.party
    battler:setAnimation("team/punch_a")
    Game.battle:powerAct("double_cut", battler, "orange")

    elseif name == "Patience" then
    local user = Game.battle.party
    Game.battle:powerAct("patience", battler, "aqua")



    else --this fixes potential softlocks
         if super.onAct(battler, name) == nil then
            if name == "Check" then
                self:onCheck(battler)
                return self:getCheckText(battler)
            end
        end   
    end
end


return EnemyBattler