local MagicButton, super = HookSystem.hookScript(MagicButton)

--vessel pseudo unique button
function MagicButton:getTexture()
    if self.battler.chara.id == "vessel" then
        return Assets.getTexture("ui/battle/btn/vessel/magic_vessel")
    end
    return super.getTexture(self)
end

function MagicButton:getHoveredTexture()
    if self.battler.chara.id == "vessel" then
        return Assets.getTexture("ui/battle/btn/vessel/magic_vessel_h")
    end
    return super.getHoveredTexture(self)
end

function MagicButton:getSpecialTexture()
    if self.battler.chara.id == "vessel" then
        return Assets.getTexture("ui/battle/btn/vessel/magic_vessel_a")
    end
    return super.getSpecialTexture(self)
end

function MagicButton:getDisabledTexture()
    if self.battler.chara.id == "vessel" then
        return Assets.getTexture("ui/battle/btn/vessel/magic_vessel_d")
    end
    return super.getDisabledTexture(self)
end

return MagicButton