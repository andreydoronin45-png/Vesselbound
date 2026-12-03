
local Game, super = HookSystem.hookScript(Game)

function Game:load(...)
    super.load(self, ...)

    local ralsei = self:getPartyMember("ralsei")
    if ralsei and not ralsei:hasSpell("fire_shock") then
        ralsei:addSpell("fire_shock")
    end
end

function Game:encounter(encounter, transition, enemy, context)
    local encounter_id = type(encounter) == "string" and encounter or encounter and encounter.id
    if encounter_id == "ralsei" and not self.battle then
        local ralsei = self:getPartyMember("ralsei")
        assert(ralsei, "The Ralsei encounter requires Ralsei in the party data")
        local previous_party = self.party
        local solo_party = {ralsei}
        self.party = solo_party
        self.vesselbound_pending_party = solo_party
        local ok, err = pcall(super.encounter, self, encounter, transition, enemy, context)
        self.vesselbound_pending_party = nil
        if not ok then
            self.party = previous_party
            error(err, 0)
        end
        if self.battle then
            self.battle.vesselbound_previous_party = previous_party
            self.battle.vesselbound_solo_ralsei = true
        else
            self.party = previous_party
        end
        return
    end
    if (encounter_id == "kris" or encounter_id == "roaring_knight_kris") and not self.battle then
        local previous_party = self.party
        local soul = self:getPartyMember("SOUL")
        assert(soul, "The Kris encounter requires SOUL_lib")
        local previous_appearance
        if encounter_id == "roaring_knight_kris" then
            previous_appearance = {}
            for _, id in ipairs({"susie", "ralsei"}) do
                local chara = self:getPartyMember(id)
                local buffs = {}
                for stat, value in pairs(chara:getStatBuffs()) do
                    buffs[stat] = value
                end
                previous_appearance[id] = {
                    color = chara.color,
                    soul_priority = chara.soul_priority,
                    buffs = buffs,
                }
            end
        end
        local soul_party = {soul}
        self.party = soul_party
        self.vesselbound_pending_party = soul_party
        local ok, err = pcall(super.encounter, self, encounter, transition, enemy, context)
        self.vesselbound_pending_party = nil
        if not ok then
            self.party = previous_party
            error(err, 0)
        end
        if self.battle then
            self.battle.vesselbound_previous_party = previous_party
            self.battle.vesselbound_previous_appearance = previous_appearance
        else
            self.party = previous_party
        end
        return
    end
    return super.encounter(self, encounter, transition, enemy, context)
end

function Game:gameOver(...)
    local battle = self.battle
    local enc_id = battle and battle.encounter and battle.encounter.id
    local is_redacted = battle and battle:getEnemyBattler("redacted") ~= nil
    local result = super.gameOver(self, ...)
    if is_redacted and self.state == "GAMEOVER" and self.gameover then
        self.gameover.redacted_encounter_id = enc_id
    end
    if self.state == "GAMEOVER" and battle and battle.vesselbound_solo_ralsei
        and battle.vesselbound_previous_party then
        self.party = battle.vesselbound_previous_party
    end
    return result
end

function Game:update(...)
    super.update(self, ...)

    if self.gaster_ending_pending and self.state == "OVERWORLD" and self.world then
        self.gaster_ending_pending = false
        self.world:startCutscene("gaster_ending", "gaster_ending")
    end
end

return Game
