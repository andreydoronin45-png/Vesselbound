local PartyMember, super = HookSystem.hookScript(PartyMember)
--this hook is about timed buffs logic



function PartyMember:addStatBuff(stat, amount, max, turns) -- changed so addStatBuff supports temporary buffs per turns
	local buffs = self:getStatBuffs()
	local previous_amount = buffs[stat] or 0
	super.addStatBuff(self, stat, amount, max)

	local applied_amount = buffs[stat] - previous_amount
	turns = turns or -1
	if applied_amount ~= 0 then
		self.timed_stat_buffs = self.timed_stat_buffs or {}
		table.insert(self.timed_stat_buffs, {
			stat = stat,
			amount = applied_amount,
			turns = turns,
		})
	end
end

function PartyMember:onTurnStart(battler) --counts down each turn
	-- perseverance immediatelty runs out next turn
	if self.perseverance == true then
		self.perseverance = false
	end

	local timed_buffs = self.timed_stat_buffs
	if timed_buffs then
		for index = #timed_buffs, 1, -1 do
			local buff = timed_buffs[index]
			if buff.turns > 0 then
				buff.turns = buff.turns - 1
			end

			if buff.turns == 0 then
				local buffs = self:getStatBuffs()
				buffs[buff.stat] = (buffs[buff.stat] or 0) - buff.amount
				if buffs[buff.stat] == 0 then
					buffs[buff.stat] = nil
                    --print(battler, "buffs has expired")
				end
				table.remove(timed_buffs, index)
                
			end
		end

		if #timed_buffs == 0 then
			self.timed_stat_buffs = nil
		end
	end

if self.regen then --regen health logic
	local regen = self.regen
	if regen then
		if regen.turns > 0  and Game.battle.turn_count >1 then
				battler:heal(regen.amounts)
				regen.turns = regen.turns - 1

			end
			if regen.turns <= 0 or Game.battle.turn_count <=1 then
					self.regen = nil

			end

		end

	end

	local weapon = battler.chara:getWeapon() --Tough Gloves passive
	if weapon and weapon.id == "tough_gloves" and Game.battle.turn_count >1 then
	Game:giveTension(10)
	print("gainTP")
	Assets.playSound("cardrive", 1.25, 0.8)
	end

	super.onTurnStart(self, battler)
end


function PartyMember:resetBuffs() --hooked so it can resets timed buffs table too
	self.timed_stat_buffs = nil
	super.resetBuffs(self)
end


return PartyMember