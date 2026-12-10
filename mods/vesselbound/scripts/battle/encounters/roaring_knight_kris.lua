local KnightEncounter, super = Class(Encounter)

function KnightEncounter:init()
    super.init(self)
    self.text = "* The last prophecy..."
    self.music = "blackened_knife"
    self.background = false
    self.merciless = true
    self.knightmare_revival_actions = true
    self.merciless_losses = {}
    self.merciless_pending = {}

    self.fountain_light_fx = true 
    self.enemy_fx = false         

    self:addEnemy("roaring_knight_kris")
end

function KnightEncounter:registerActionButtons()
end

function KnightEncounter:onPartySelect(state_reason, party_index)
    local selected = Game.battle.selected_spell
    if state_reason == "SPELL" and selected and selected.data and selected.data.id == "rudewake" then
        local target = Game.battle.party[party_index]
        if not selected.data:canRevive(target) then
            Assets.playSound("ui_cant_select")
            return true
        end
    end
    return super.onPartySelect(self, state_reason, party_index)
end

function KnightEncounter:createSoul(x, y, color)
    local soul = CyanSoul(x, y, color)
    soul:setCyanActive(false)
    return soul
end

function KnightEncounter:mercilessMultiplier(chara)
    local battler = Game.battle:getPartyBattler(chara.id)
    return battler and battler.connected and 3 or 1
end

function KnightEncounter:mercilessOriginal(chara)
    self.merciless_original = self.merciless_original or {}
    if not self.merciless_original[chara] then
        self.merciless_original[chara] = (chara:getBaseStat("health") + chara:getEquipmentBonus("health") + chara:getStatBuff("health")) / self:mercilessMultiplier(chara)
    end
    return self.merciless_original[chara]
end

function KnightEncounter:onBattleStart()
    for _, battler in ipairs(Game.battle.party) do
        self:mercilessOriginal(battler.chara)
    end
end

function KnightEncounter:mercilessStage()
    local vessel = Game.battle:getPartyBattler("vessel")
    if not vessel then return 0 end
    local fraction = vessel.chara:getStat("health") / math.max(1, self:mercilessOriginal(vessel.chara) * self:mercilessMultiplier(vessel.chara))
    return fraction <= 0.25 and 3 or fraction <= 0.5 and 2 or fraction <= 0.75 and 1 or 0
end

function KnightEncounter:isAutoHealingEnabled(battler)
    return false
end

function KnightEncounter:canMercilessTarget(battler)
    return battler and not battler.merciless_shattered
        and (not battler.usedup or (battler.chara.id == "vessel" and battler.is_down))
end

function KnightEncounter:showSmallSlash(battler)
    local battle = Game.battle
    if battle.knightmare_red_friendling_hit or not battler.parent then return end
    local x, y = battler:getRelativePos(battler.width / 2, battler.height / 2, battle)
    local slash = Sprite("effects/attack/knightmare_smallslash", x, y)
    slash:setOrigin(0.5, 0.5)
    slash:setScale(2)
    slash.layer = battler.layer + 0.01
    battle:addChild(slash)
    slash:play(1 / 15, false, function(sprite) if sprite.parent then sprite:remove() end end)
end

function KnightEncounter:mercilessTarget(excluded)
    local list = {}
    for _, battler in ipairs(Game.battle.party) do
        if battler ~= excluded and self:canMercilessTarget(battler) then
            list[#list + 1] = battler
        end
    end
    return #list > 0 and TableUtils.pick(list) or nil
end

function KnightEncounter:playMercilessSound()
    Assets.playSound("merciless_swoon_all", 1, 0.85)
    Assets.playSound("merciless_dash", 1, 0.8)
    Assets.playSound("merciless_impact", 1, 0.8)
    Assets.playSound("merciless_impact", 1, 0.5)
end

function KnightEncounter:mercilessHit(battler)
    if not self:canMercilessTarget(battler) then return end
    local chara = battler.chara
    local before = chara:getStat("health")
    self:mercilessOriginal(chara)
    local old_stage = self:mercilessStage()
    self.merciless_losses[chara] = (self.merciless_losses[chara] or 0) + math.min(40, before) * (3 / self:mercilessMultiplier(chara))
    self:playMercilessSound()
    local number = battler:statusMessage("damage", math.min(40, before), {1, 1, 1}, true)
    number.font = Assets.getFont("merciless_numbers")
    Game.battle:shakeCamera(4)
    if chara.id == "vessel" then
        local stage = self:mercilessStage()
        if stage > old_stage then self.merciless_pending.soul = stage end
    end
    if chara:getStat("health") <= 0 then
        battler.merciless_shattered = true
        battler.merciless_shatter_time = 0
        battler.targeted = false
        battler.should_darken = false
        chara:setHealth(0)
        if chara.id == "susie" then
            battler:toggleOverlay(true)
            battler.overlay_sprite:setSprite("fell")
        end
        self.merciless_pending[chara.id] = true
        if chara.id == "vessel" then
            self.merciless_gameover = true
            local battle = Game.battle
            local x, y = battle:getSoulLocation()
            battle.music:stop()
            for _, wave in ipairs(battle.waves) do wave:onEnd(true) end
            Game:gameOver(x, y)
            if Game.gameover and Game.gameover.soul then
                Game.gameover.soul:setSprite("player/merciless_3_mask")
                Game.gameover.soul:setColor(0.60, 0.64, 0.64)
            end
            return
        end
    end
end

function KnightEncounter:getEncounterText()
    local pending = self.merciless_pending
    local susie = Game.battle:getPartyBattler("susie")
    local ralsei = Game.battle:getPartyBattler("ralsei")
    local lines = {}
    if pending.susie or pending.ralsei then
        if susie and susie.merciless_shattered and ralsei and ralsei.merciless_shattered then
            lines[#lines + 1] = "[voice:kris][color:#FF8000][shake:1]* Oops! Missed a spot![shake:0][color:reset]"
        elseif pending.susie then
            lines[#lines + 1] = "[voice:kris][color:#FF8000][shake:1]* Hahaha! I've seen you take worse![shake:0][color:reset]"
        else
            lines[#lines + 1] = "[voice:kris][color:#FF8000][shake:1]* Aww, it's okay not to smile![shake:0][color:reset]"
        end
    end
    if pending.soul then
        lines[#lines + 1] = ({"[style:GONER]* Your form weakens", "* Your shape destabilizes", "[color:red][shake:1]* Shattering…[shake:0][color:reset]"})[pending.soul]
    end
    self.merciless_pending = {}
    if #lines > 0 then return table.concat(lines, "\n") end
    return super.getEncounterText(self)
end

function KnightEncounter:onTurnEnd()
    self.knife_reward_tp = 0
    self.merciless_forced = nil
    self.merciless_excluded = nil
end

function KnightEncounter:clearMerciless()
    self.merciless = false
    for _, battler in ipairs(Game.battle.party) do
        battler.merciless_shattered = nil
        if battler.chara:getHealth() <= 0 then
            battler.chara:setHealth(battler.chara:autoHealAmount())
            battler:revive()
        end
    end
    self.merciless_losses = {}
end

return KnightEncounter
