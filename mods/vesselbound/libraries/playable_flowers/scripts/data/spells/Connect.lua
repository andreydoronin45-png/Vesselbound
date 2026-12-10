local Connect, super = Class(Spell, "connect")

function Connect:init()
    super.init(self)
    
    self.name = "Connect"
    
    self.cast_name = nil
    self.color = {1,0,0}
    self.cast_anim = "other/connect"

    self.effect = "?"
    
    self.description = "Connect for 3 turns: 2x AT, DF and MAG (FireShock uses 1.5x MAG), triple max HP."
    
    self.cost = 100

    
    self.target = "ally"

    
    self.tags = {"merge"}
end


function Connect:onStart(user, target)
    local battle = Game.battle
    local action = battle:getCurrentAction()
    local animated, text_done, started = false, false, false
    local function pending()
        return Game.battle == battle and action and not battle.processed_action[action]
            and battle.processing_action == action
    end
    local function cast()
        if started or not animated or not text_done or not pending() then return end
        if battle.state ~= "ACTIONS" or battle.cutscene then return end
        started = true
        battle:clearActionIcon(user)
        if self:onCast(user, target) ~= false then
            battle:finishAction(action)
        end
    end
    battle:battleText(self:getCastMessage(user, target), function()
        text_done = true
        battle.timer:after(0, cast)
    end)
    user:setAnimation(self:getCastAnimation(), function()
        animated = true
        cast()
    end)
    local elapsed = 0
    battle.timer:every(0.1, function()
        if started or not pending() then return false end
        elapsed = elapsed + 0.1
        if not user.sprite.playing or user.sprite.anim ~= self:getCastAnimation() or elapsed >= 2 then
            animated = true
        end
        -- A skipped/replaced text box may no longer have its original callback.
        if battle.state == "ACTIONS" then text_done = true end
        cast()
        if started then return false end
    end)
end

function Connect:onCast(user, target)
    local battle = Game.battle
    if not battle or not user or not target or not user:isActive() then return end
    if user == target then
        user:heal(666)
        return
    end
    if user.usedup or target.usedup or target.connected or target.merciless_shattered
        or not TableUtils.contains(battle.party, target) then return end
    for _, battler in ipairs(battle.party) do
        if battler.connected then return end
    end
    local action = battle:getCurrentAction()
    local cutscene = battle:startCutscene("connect", "connect", user, target)
    if not cutscene then return end
    cutscene:after(function()
        if Game.battle ~= battle or battle.state ~= "CUTSCENE" then return end
        battle:finishAction(action)
        battle:setState("ACTIONS", "CUTSCENE")
    end)
    return false
end

return Connect
