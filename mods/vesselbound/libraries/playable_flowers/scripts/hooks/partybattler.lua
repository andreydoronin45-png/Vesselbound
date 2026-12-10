local PartyBattler, super = HookSystem.hookScript(PartyBattler)










function PartyBattler.init(self, chara, x, y) 
    super.init(self, chara, x, y)
    self.connected = false
    self.usedup = false
    self.connected_afterimage_timer = 0
    self.connected_drain_timer = 0
    if self.chara.id == "vessel" then
        self.savedata = {}
        print("clear_data")
    end
   
end

function PartyBattler:heal(...) 
    if self.usedup then
        

        return 0
    end
    return super.heal(self, ...)
end

function PartyBattler:revive() 
    if self.usedup then
        self:statusMessage("msg", "miss", {1,0,0})
        return
    end
    return super.revive(self)
end




function PartyBattler:addRegen(amount, turn, target) 
   
    target.chara.regen = {
        amounts = amount,
        turns = turn,
    }
end


function PartyBattler:checkHealth(swoon) 
	if self.chara.perseverance == true then
		if self.chara.health <=0 then
			self:flash(nil,nil,nil,nil,{200/255, 0, 1}) 
			self.chara.health = 1
		end
    end
    return super.checkHealth(self, swoon)
end


function PartyBattler:onConnect() 
    if self.connected or not self.chara or self.merciless_shattered then return end
    local encounter = Game.battle and Game.battle.encounter
    local raw_health = self.chara:getBaseStat("health") + self.chara:getEquipmentBonus("health") + self.chara:getStatBuff("health")
    self.old_color = self.chara.color
    self.connected = true
    self.connected_afterimage_timer = 0
    self.connected_drain_timer = 0
    self.connection_expiry_turn = Game.battle and (Game.battle.turn_count + 3) or nil
    self.previous_soul_priority = self.chara.soul_priority
    self.connection_bonuses = {}

    local stat_names = {"attack", "defense", "magic"}

    for _, name in ipairs(stat_names) do
        local value = self.chara:getStat(name)
        local bonus = value
        self.chara:addStatBuff(name, bonus)
        self.connection_bonuses[name] = bonus
    end
    local bonus_health = encounter and encounter.merciless and raw_health or self.chara:getStat("health")
    local health_bonus = bonus_health * 2
    self.chara:addStatBuff("health", health_bonus)
    self.connection_bonuses.health = health_bonus
    self.chara.soul_priority = 10

    if self.chara.id == "noelle" then
        local actor = self.chara:getActor()
        if actor then
            self.previous_weirder = actor.weirder
            actor.weirder = true
        end
    end


end


function PartyBattler:onDisconnect()
    if not self.connected then return end
    local encounter = Game.battle and Game.battle.encounter
    local previous_hp = self.chara and self.chara:getHealth()
    if self.chara then
        for stat, amount in pairs(self.connection_bonuses or {}) do
            self.chara:addStatBuff(stat, -amount)
        end
    end
    self.connection_bonuses = nil
    self.connected_drain_timer = 0
    self.connection_expiry_turn = nil
    self.connected = false
    if self.chara then
        self.chara.color = self.old_color or self.chara.color
        self.chara.soul_priority = self.previous_soul_priority
    end
    self.old_color = nil
    self.previous_soul_priority = nil
    if self.chara and self.chara.id == "noelle" then
        local actor = self.chara:getActor()
        if actor then actor.weirder = self.previous_weirder end
    end
    self.previous_weirder = nil
    if self.chara then
        local max_hp = self.chara:getStat("health")
        if encounter and encounter.merciless then
            local hp = self.merciless_swooned and previous_hp <= 0 and -999
                or (previous_hp > 0 and math.ceil(previous_hp / 3) or math.floor(previous_hp / 3))
            self.chara:setHealth(math.min(hp, max_hp))
        else
            self.chara:setHealth(math.min(self.chara:getHealth(), max_hp))
        end
        self:checkHealth(false)
    end
end

function PartyBattler:update() 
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
