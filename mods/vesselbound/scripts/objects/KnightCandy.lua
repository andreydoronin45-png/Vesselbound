local KnightCandy, super = Class(Sprite)

function KnightCandy:init(x, y)
    super.init(self, "bullets/knight_candy", x, y)
    self:setOrigin(0.5, 0.5)
    self:setScale(2)
    self.layer = BATTLE_LAYERS["above_bullets"]
    self.age = 0
    self.color_timer = 0
    self.color_step = 0
end

function KnightCandy:update()
    super.update(self)
    self.age = self.age + DTMULT
    self.color_timer = self.color_timer + DTMULT
    while self.color_timer >= 6 do
        self.color_timer = self.color_timer - 6
        self.color_step = self.color_step + 1
    end
    local blend = math.abs(math.sin(self.color_step / 3))
    self:setColor((36 + (254 - 36) * blend) / 255, 1, (145 * blend) / 255)
    if self.age > 150 then
        self:remove()
        return
    end
    self.visible = self.age <= 120 or math.floor(self.age) % 2 == 0
    if self.age < 10 then return end
    local battle = Game.battle
    local soul = battle and battle.soul
    if not soul or not soul.active or not soul.visible then return end
    local dx, dy = soul.x - self.x, soul.y - self.y
    if dx * dx + dy * dy > 16 * 16 then return end

    local alive = {}
    for _, battler in ipairs(battle.party or {}) do
        if battler.chara and not battler.usedup and battler.chara:getHealth() > 0 then
            alive[#alive + 1] = battler
        end
    end
    if #alive > 0 then
        alive[love.math.random(#alive)]:heal(25)
    end
    Assets.playSound("power")
    self:remove()
end

return KnightCandy
