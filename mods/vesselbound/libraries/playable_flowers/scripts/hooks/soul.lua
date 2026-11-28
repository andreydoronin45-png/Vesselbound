local Soul, super = HookSystem.hookScript(Soul)


function Soul:onWaveStart() --faded ribbon and toy knife buffs
    local weapon
    for _, battler in ipairs(Game.battle.party) do
        if battler.chara:checkArmor("faded_ribbon") then
            self.speed = self.speed * 1.12
        end
        if battler.chara:checkWeapon("toy_knife") then
            self.graze_time_factor = self.graze_time_factor/1.15
         end
    end
end

return Soul