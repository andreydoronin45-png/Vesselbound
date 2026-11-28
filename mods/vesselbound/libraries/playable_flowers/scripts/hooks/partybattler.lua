local PartyBattler, super = HookSystem.hookScript(PartyBattler)

---@param amount number
---@param turns integer
---@param target PartyBattler
---@param caster PartyBattler?
---@param connected boolean 
---@param old_color Color



function PartyBattler.init(self, chara, x, y) --Vessel stuff
    super.init(self, chara, x, y)
    self.connected = false
    self.usedup = false
    self.connected_afterimage_timer = 0
    if self.chara.id == "vessel" then
        self.savedata = {}
        print("clear_data")
    end
   
end

function PartyBattler:heal(...) --Vessel is terminated, cant be brought back for the fight
    if self.usedup then
        --self:statusMessage("msg", "miss", {1,0,0})

        return 0
    end
    return super.heal(self, ...)
end

function PartyBattler:revive() -- no revive
    if self.usedup then
        self:statusMessage("msg", "miss", {1,0,0})
        return
    end
    return super.revive(self)
end



-- Green's healing over time
function PartyBattler:addRegen(amount, turn, target) 
   -- print("target healing"..amount.."over"..turn)
    target.chara.regen = {
        amounts = amount,
        turns = turn,
    }
end

--perseverance status
function PartyBattler:checkHealth(swoon) 
	if self.chara.perseverance == true then
		if self.chara.health <=0 then
			self:flash(nil,nil,nil,nil,{200/255, 0, 1}) 
			self.chara.health = 1
		end
    end
    return super.checkHealth(self, swoon)
end


function PartyBattler:onConnect() --Vessel connect spell.
    self.old_color = self.chara.color
    self.connected = true
    self.connected_afterimage_timer = 0
    
    local stat_names = {"attack", "defense", "magic"}

    for _, name in ipairs(stat_names) do
        local value = self.chara:getStat(name)
        self.chara:addStatBuff(name, value)
    end
    local bonus_health = self.chara:getStat("health")
    self.chara:addStatBuff("health", bonus_health*2)
    self.chara.soul_priority = 10

    if self.chara.id == "noelle" then
        local actor = self.chara:getActor()
        actor.weirder = true
    end


end

function PartyBattler:update() --emit funny red outline, should kris not have it?
    super.update(self)
    if self.connected and self.sprite and self.parent and not Kristal.Config["simplifyVFX"] then
        self.connected_afterimage_timer = self.connected_afterimage_timer + DTMULT
        local interval = self.sprite.anim == "battle/idle" and 10 or 4
        if self.connected_afterimage_timer >= interval then
            self.connected_afterimage_timer = self.connected_afterimage_timer - interval

            local afterimage = AfterImage(self.sprite, 1.5, 0.05)
            afterimage:addFX(OutlineFX({1, 0, 0, 1}, {thickness = 2, cutout = true}))
            self.parent:addChild(afterimage)
            Game.battle.timer:tween(1.5, afterimage, {
                x = afterimage.x - 4,
                y = afterimage.y - 4,
            }, "out-quad")
        end
    end

end

return PartyBattler