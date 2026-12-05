---@class ActionBoxDisplay : Object
---@overload fun(...) : ActionBoxDisplay
local ActionBoxDisplay, super = Class(Object)

function ActionBoxDisplay:init(actbox, x, y)
    super.init(self, x, y)

    self.font = Assets.getFont("smallnumbers")

    self.actbox = actbox
end

function ActionBoxDisplay:draw()
    if Game.battle.current_selecting == self.actbox.index then
        Draw.setColor(self.actbox.battler.chara:getColor())
    else
        Draw.setColor(PALETTE["action_strip"], 1)
    end

    love.graphics.setLineWidth(2)
    love.graphics.line(0  , Game:getConfig("oldUIPositions") and 2 or 1, 213, Game:getConfig("oldUIPositions") and 2 or 1)

    love.graphics.setLineWidth(2)
    if Game.battle.current_selecting == self.actbox.index then
        love.graphics.line(1  , 2, 1,   36)
        love.graphics.line(212, 2, 212, 36)
    end

    Draw.setColor(PALETTE["action_fill"])
    love.graphics.rectangle("fill", 2, Game:getConfig("oldUIPositions") and 3 or 2, 209, Game:getConfig("oldUIPositions") and 34 or 35)

    local battler = self.actbox.battler
    if battler.merciless_shattered then
        local t = battler.merciless_shatter_time or 0
        local y = 22 - self.actbox.data_offset
        local stone = Assets.getTexture("ui/battle/merciless_stone")
        Draw.setColor(1, 1, 1, 1)
        if t < 50 / 30 then
            love.graphics.draw(stone, 128 + (self.actbox.merciless_shake_x or 0), y + (self.actbox.merciless_shake_y or 0))
        elseif t < 90 / 30 then
            self.merciless_left = self.merciless_left or love.graphics.newQuad(0, 0, 38, 9, 76, 9)
            self.merciless_right = self.merciless_right or love.graphics.newQuad(38, 0, 38, 9, 76, 9)
            love.graphics.draw(stone, self.merciless_left, 126, y)
            love.graphics.draw(stone, self.merciless_right, 168, y)
        end
        super.draw(self)
        return
    end
    Draw.setColor(PALETTE["action_health_bg"])
    love.graphics.rectangle("fill", 128, 22 - self.actbox.data_offset, 76, 9)

    local chara = battler.chara
    local max_hp = chara:getStat("health")
    local encounter = Game.battle.encounter
    local original_hp = max_hp
    if encounter.merciless then
        original_hp = encounter:mercilessOriginal(chara) * encounter:mercilessMultiplier(chara)
    end
    local health = (chara:getHealth() / math.max(1, original_hp)) * 76
    local limit = math.max(0, math.min(76, math.ceil(76 * max_hp / math.max(1, original_hp))))
    if health > 0 then
        Draw.setColor(chara:getColor())
        love.graphics.rectangle("fill", 128, 22 - self.actbox.data_offset, math.min(limit, math.ceil(health)), 9)
    end
    if encounter.merciless and limit < 76 then
        local stone = Assets.getTexture("ui/battle/merciless_stone")
        local cap = Assets.getTexture("ui/battle/merciless_cap")
        local y = 22 - self.actbox.data_offset
        Draw.setColor(1, 1, 1, 1)
        self.merciless_stone_quad = self.merciless_stone_quad or love.graphics.newQuad(0, 0, 76, 9, 76, 9)
        self.merciless_stone_quad:setViewport(limit, 0, 76 - limit, 9)
        love.graphics.draw(stone, self.merciless_stone_quad, 128 + limit, y)
        self.merciless_cap_quad = self.merciless_cap_quad or love.graphics.newQuad(66, 0, 1, 9, 76, 9)
        love.graphics.draw(cap, self.merciless_cap_quad, 128 + limit, y)
    end


    local color = PALETTE["action_health_text"]
    if health <= 0 then
        color = PALETTE["action_health_text_down"]
    elseif (self.actbox.battler.chara:getHealth() <= (self.actbox.battler.chara:getStat("health") / 4)) then
        color = PALETTE["action_health_text_low"]
    else
        color = PALETTE["action_health_text"]
    end


    local health_offset = 0
    health_offset = (#tostring(self.actbox.battler.chara:getHealth()) - 1) * 8

    Draw.setColor(color)
    love.graphics.setFont(self.font)
    love.graphics.print(self.actbox.battler.chara:getHealth(), 152 - health_offset, 9 - self.actbox.data_offset)
    Draw.setColor(PALETTE["action_health_text"])
    love.graphics.print("/", 161, 9 - self.actbox.data_offset)
    local string_width = self.font:getWidth(tostring(self.actbox.battler.chara:getStat("health")))
    Draw.setColor(color)
    love.graphics.print(self.actbox.battler.chara:getStat("health"), 205 - string_width, 9 - self.actbox.data_offset)

    super.draw(self)
end

return ActionBoxDisplay