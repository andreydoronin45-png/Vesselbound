---@class ElectroKnifeObject : Sprite
---@overload fun(...) : ElectroKnifeObject
local ElectroKnifeObject, super = Class(Sprite)

function ElectroKnifeObject:init(red, user, target, actor, x, y, tx, ty, damage, after)
    super.init(self, "effects/aqua/knife_a", x, y)

    self:setOrigin(0.5, 0.5)
    self:setScale(1)
    self.effect = Sprite("effects/seth/slam", tx, ty) --change later
    self.effect:pause()
    self.effect:setOrigin(0.5, 0.5)
    self.effect:setScale(2)

    --self:play(1/10, true)
    self.target = target
    self.damage = damage
    self.user = user
    self.actor = actor
    self.target_x = tx
    self.target_y = ty
    self.after_func = after

    self.rotation = 0
    self.physics.speed = 0
    self.physics.friction = 0
    --self.physics.direction
    self.physics.match_rotation = true
    self.phase = "start"
    self.spin_timer = 50
    self.spin_speed = 0
    self.battle_turn = 0
    self.duration = 4


end


function ElectroKnifeObject:update()
    self.layer = self.target.layer - 1

    if self.phase == "start" then
        self.phase = "waiting"
        Game.battle.timer:script(function(wait)
            wait(0)
            self:setSprite("effects/aqua/knife_b")
            self:flash(nil,nil,nil,nil,{1, 0, 1})
            Assets.playSound("boost")
            Assets.playSound("snd_seth_spark", 0.75)
            wait(0.5)
            self:play(1/10)
            self.physics.match_rotation = false
            self.phase = "spin"
            self.physics.speed = 0
        end)

    elseif self.phase == "spin" then
        self.spin_speed = self.spin_speed + 0.12 * DTMULT
        self.rotation = self.rotation + self.spin_speed * DTMULT
        self.spin_timer = self.spin_timer - DTMULT
        if self.spin_timer <=0 then
            self.phase = "shoot"
            self.physics.direction = Utils.angle(self.x, self.y, self.target_x, self.target_y + math.random(-self.target.height, self.target.height))
            self.spin_speed = 0
            self.rotation = self.physics.direction
            self.physics.match_rotation = true
            self.physics.speed = 80
        end



    elseif self.phase == "shoot" then
        self.rotation = self.physics.direction
        self.physics.speed = self.physics.speed + DTMULT ^ 3
        if math.abs(self.x - (self.target_x + self.target.width)) <=self.target.width*1.5 then
        --if Utils.dist(self.x, self.y, self.target_x, self.target_y) < 10 then

            self.phase = "stuck"
           -- print("hit!")
           Assets.playSound("break1")

            self.physics.speed = 0
            self:setPosition(self.target_x, self.y)
             self.target:hurt(math.ceil(self.damage/1.5), self.actor) --aqua damage 2/3
            if self.after_func then
                self.after_func(self)
                self.after_func = nil
            end
        end

    elseif self.phase == "stuck" then
        if self.target == nil then
            self:flash()
            self:remove()
            super.update(self)
            return
        end
        self:setPosition(self.target_x - self.target.width, self.y)
        if Game.battle.turn_count ~= self.battle_turn then
            if self.target.health < self.damage/2 then
                self.target:hurt(self.target.health -1, self.user)
            else
                self.target:hurt(math.ceil(self.damage/1.5), self.user) --seth damage 2/3
            end
        Game.battle.timer:script(function(wait)

            self.effect:setSprite("effects/seth/slam")
            self.effect:play(1/10, true)
            Game.battle:addChild(self.effect)
            Assets.playSound("snd_seth_sparkeffect", 0.6)
            wait(1)
            self.effect:setSprite(nil)
        end)


            self.battle_turn = Game.battle.turn_count
            self.duration = self.duration - 1

            if self.duration <= 0 or self.target.health <=1 then
                self:flash()
                self:remove()
            end
        end
    end

    super.update(self)
end

return ElectroKnifeObject