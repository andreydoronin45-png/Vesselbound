local CyanSoul, super = Class(Soul)

local CYAN = {0, 1, 1}
local RED = {1, 0, 0}

function CyanSoul:init(x, y, color)
    super.init(self, x, y, color)

    self:setColor(CYAN)


    self.graze_collider.collidable = true
    self.patience_held = false
    self.allow_focus = false
    self.aqua_circle = aqua_circle(false, 0, 0)
    self:addChild(self.aqua_circle)
    
    self.aqua_circle.growth_step = 0.12
    self.custom_grazed = {}

    self.facing = "down"
    self.facing_angle = math.pi / 2
    self.base_rotation = 0
    self.current_rotation = 0
    self.sprite.rotation = 0

    self.speed = 3.2 

    self.charge_time = 0
    self.full_charge_time = 0.80
    self.charge_start_time = 0.10
    self.charge_sound_time = 0.20
    self.charge_sfx = nil

    self.spinning = false
    self.spin_timer = 0
    self.afterimage_timer = 0
    self.spin_from_rotation = 0
    self.spin_angle = 0
    self.spin_duration = 0
    self.full_spin_duration = 0.48 / 1.10

    self.controls_locked = false
    self.cyan_active = true
end

function CyanSoul:setCyanActive(active)
    if self.knight_clash then
        self.knight_clash = nil
        self:stopShake()
    end
    self.cyan_active = active ~= false
    self.sprite:setSprite("player/heart_dodge")
    self.sprite.x, self.sprite.y = 0, 0
    self:setColor(self.cyan_active and CYAN or RED)
    self.speed = self.cyan_active and 3.2 or 4

    self.graze_collider.collidable = true
    self.custom_grazed = {}
    self.patience_held = false
    if self.graze_sprite then
        self.graze_sprite.timer = 0
        self.graze_sprite.visible = false
    end
    if self.aqua_circle then self.aqua_circle:shrink() end
    self:stopChargeSound()
    self.charge_time = 0
    if self.spin_visual and self.spin_visual.parent then self.spin_visual:remove() end
    self.spin_visual = nil

    self.facing = "down"
    self.facing_angle = math.pi / 2
    self.base_rotation = 0
    self.current_rotation = 0
    self.spinning = false
    self.sprite.rotation = 0
end

function CyanSoul:setControlsLocked(locked)
    self.controls_locked = locked
    if locked then
        self:stopChargeSound()
        self.charge_time = 0
        self.spinning = false
        if self.spin_visual and self.spin_visual.parent then self.spin_visual:remove() end
        self.spin_visual = nil
        self.current_rotation = 0
        self.sprite.rotation = 0
        self.patience_held = false
        self.graze_collider.collidable = false
        if self.aqua_circle then self.aqua_circle:shrink() end
    end
end

function CyanSoul:transitionTo(x, y, should_destroy)
    super.transitionTo(self, x, y, should_destroy)
end

function CyanSoul:doMovement()
    if self.knight_clash then self.moving_x, self.moving_y = 0, 0 return end
    if self.controls_locked then
        self.moving_x, self.moving_y = 0, 0
        return
    end
    if not self.cyan_active then
        self.speed = 4
        self.current_rotation = 0
        self.base_rotation = 0
        self.sprite.rotation = 0
        super.doMovement(self)
        return
    end

    local spinning_now = self.spinning or (self.spin_visual and self.spin_visual.parent)


    self.speed = spinning_now and 5 or (self:isPatienceActive() and 2.8 or 3.2)
    local encounter = Game.battle and Game.battle.encounter
    if encounter and encounter.merciless and encounter:mercilessStage() == 3 then self.speed = self.speed * 0.9 end
    super.doMovement(self)
    if not self.knight_clash and self.spinning and self.spin_visual and self.spin_visual.parent then
        self.spin_visual:syncToSoul(true)
    end
end


function CyanSoul:isPatienceActive()
    return self.cyan_active and self.patience_held and not self.controls_locked
        and not self.spinning
        and not (self.spin_visual and self.spin_visual.parent)
end

function CyanSoul:startChargeSound()
    if self.charge_sfx then return end

    self.charge_sfx = Assets.getSound("chargeshot_charge")
    if not self.charge_sfx then return end
    self.charge_sfx:setLooping(true)
    self.charge_sfx:setPitch(0.1)
    self.charge_sfx:setVolume(0.3)
    self.charge_sfx:play()
end

function CyanSoul:stopChargeSound()
    if self.charge_sfx then
        self.charge_sfx:stop()
        self.charge_sfx = nil
    end
end

function CyanSoul:getChargeTier()
    local progress = Utils.clamp(self.charge_time / self.full_charge_time, 0, 1)
    if progress < 0.25 then return 0 end
    if progress < 0.50 then return 1 end
    if progress < 0.75 then return 2 end
    if progress < 1.00 then return 3 end
    return 4
end

function CyanSoul:startSpin()


    if self.controls_locked or not self:isPatienceActive() then return false end
    local barrier_scale = self.aqua_circle and self.aqua_circle.scale_x or 0
    local barrier_fraction = Utils.clamp(barrier_scale / 1, 0, 1)
    local turns = math.max(1, math.min(8, math.ceil(barrier_fraction * 8)))

    self.spinning = true
    self.patience_held = false
    if self.aqua_circle then self.aqua_circle:shrink() end
    self.spin_timer = 0
    self.afterimage_timer = 0
    local direction = 1
    self.spin_from_rotation = 0
    if Input.down("right") then
        direction = -1
    elseif Input.down("left") then
        direction = 1
    end
    self.spin_angle = direction * (math.pi / 2) * turns

    self.spin_duration = self.full_spin_duration * (turns / 8)
    self.current_rotation = self.spin_from_rotation
    self.sprite.rotation = self.spin_from_rotation

    self.spin_visual = CyanSoulSpin(self, turns, self.spin_duration,
        self.spin_from_rotation, self.spin_angle)
    self:addChild(self.spin_visual)

    self:stopChargeSound()
    Assets.playSound("swing")

    Kristal.callEvent("onCyanSpin", self, turns, self.spin_angle)
    if Game.battle and Game.battle.encounter and Game.battle.encounter.onCyanSpin then
        Game.battle.encounter:onCyanSpin(self, turns, self.spin_angle)
    end

    return true
end

function CyanSoul:updateSpin()
    if not self.spinning then return end

    self.spin_timer = self.spin_timer + DT
    local p = Utils.clamp(self.spin_timer / self.spin_duration, 0, 1)
    local eased = 1 - ((1 - p) * (1 - p))
    self.current_rotation = self.spin_from_rotation + (self.spin_angle * eased)
    self.sprite.rotation = self.current_rotation

    if self.spin_visual and self.spin_visual.parent and self.spin_visual.syncToSoul then
        self.spin_visual:syncToSoul(true)
    end
    if self.knight_clash then return end

    if p >= 1 then
        self.spinning = false
        self.spin_timer = 0

        self.current_rotation = 0
        self.sprite.rotation = 0
    end
end

function CyanSoul:updateCharge()


    self.charge_time = 0
    if Input.pressed("confirm") and not self.spinning
        and not (self.spin_visual and self.spin_visual.parent) then
        self.patience_held = true
    end
    if self.patience_held and Input.released("confirm") then
        self:startSpin() 
    elseif self.patience_held and not Input.down("confirm") then

        self.patience_held = false
    end
end

function CyanSoul:onCollide(bullet)
    if self.knight_clash then return end
    if bullet.knight_clash_required then
        if self.spin_visual and self.spin_visual.parent and self.spin_visual.collider
            and self.spin_visual.collider:meetsObject(bullet) then
            bullet:onCyanClash(self.spin_visual)
            return
        end
        if bullet.parent and not bullet.clashing then super.onCollide(self, bullet) end
        return
    end
    if self.cyan_active and (self.spinning or
        (self.spin_visual and self.spin_visual.parent)) then
        return
    end
    super.onCollide(self, bullet)
end

function CyanSoul:update()
    if self.knight_clash then
        self.graze_collider.collidable = false
        super.update(self)
        return
    end
    if self.controls_locked then
        self:stopChargeSound()
        self.charge_time = 0
        self.patience_held = false
        self.graze_collider.collidable = false
        if self.aqua_circle then self.aqua_circle:shrink() end
        super.update(self)
        return
    end

    if self.transitioning then
        self.patience_held = false
        self.graze_collider.collidable = false
        if self.aqua_circle then self.aqua_circle:shrink() end
        super.update(self)
        return
    end

    if self.cyan_active then
        self:updateCharge()
        self:updateSpin()
        local spin_active = self.spinning or (self.spin_visual and self.spin_visual.parent)


        self.graze_collider.collidable = not spin_active
        if self:isPatienceActive() then
            self.aqua_circle:grow(1)
        else
            self.aqua_circle:shrink()
        end
    else
        self.graze_collider.collidable = true 
        self.patience_held = false
        self.aqua_circle:shrink()
        self.charge_time = 0
        self:stopChargeSound()
    end

    super.update(self)
    if Game.state == "GAMEOVER" then return end
    local encounter = Game.battle and Game.battle.encounter
    if encounter and encounter.merciless and self.cyan_active then
        local stage = encounter:mercilessStage()
        local texture = stage > 0 and ("player/merciless_" .. stage .. "_mask") or "player/heart_dodge"
        if self.sprite.texture_path ~= texture then self.sprite:setSprite(texture) end
        local color = ({{0,1,1}, {0,1,1}, {0.38,0.80,0.80}, {0.60,0.64,0.64}})[stage+1]
        self:setColor(color)
        if stage == 3 and (self.moving_x ~= 0 or self.moving_y ~= 0) then
            self.sprite.x = math.sin(Kristal.getTime() * 90) * 1.5
            self.sprite.y = math.cos(Kristal.getTime() * 110) * 1.5
        else
            self.sprite.x, self.sprite.y = 0, 0
        end
    end
    if self.cyan_active and self.spin_visual and self.spin_visual.parent then
        self.afterimage_timer = self.afterimage_timer + DTMULT
        if self.afterimage_timer >= 2 then
            self.afterimage_timer = 0
            local img = AfterImage(self.sprite, 0.5, 0.025)
            img.physics.speed = 0
            self:addChild(img)
            img.debug_select = false
        end
    end
end

function CyanSoul:draw()
    local r, g, b, a = self:getDrawColor()
    local heart_texture = Assets.getTexture(self.sprite.texture_path)
    local heart_w, heart_h = heart_texture:getDimensions()

    local yellow_timer = (self.charge_time / self.full_charge_time) * 40

    local charge_timer = yellow_timer - 35
    if charge_timer > 0 and not self.spinning then
        local scale = math.abs(math.sin(charge_timer / 10)) + 1
        love.graphics.setColor(r, g, b, a * 0.3)
        love.graphics.draw(heart_texture, 0, 0, self.current_rotation, scale, scale, heart_w/2, heart_h/2)

        scale = math.abs(math.sin(charge_timer / 14)) + 1.2
        love.graphics.setColor(r, g, b, a * 0.3)
        love.graphics.draw(heart_texture, 0, 0, self.current_rotation, scale, scale, heart_w/2, heart_h/2)
    end

    local circle_timer = math.min(yellow_timer - 15, 35)
    if circle_timer > 0 and not self.spinning then
        local circle = Assets.getTexture("cyan_soul/charge")
        love.graphics.setColor(r, g, b, a * (circle_timer / 5))
        for i = 1, 4 do
            local angle = (i * math.pi/2) - (circle_timer * math.rad(5))
            local x = math.cos(angle) * (35 - circle_timer)
            local y = math.sin(angle) * (35 - circle_timer)
            local scale = Utils.clampMap(circle_timer, 0, 35, 4, 2)
            if circle then
                x = x - circle:getWidth()/2 * scale
                y = y - circle:getHeight()/2 * scale
                love.graphics.draw(circle, x, y, 0, scale)
            else
                love.graphics.circle("fill", x, y, 2.5 * scale)
            end
        end
    end

    local old_color = self.color
    if charge_timer > 0 and not self.spinning then
        self.color = {1, 1, 1}
    end
    super.draw(self)
    self.color = old_color
end


function CyanSoul:grazeCustomHazard(hazard)
    if not self.cyan_active or not self.graze_collider.collidable
        or self.spinning or (self.spin_visual and self.spin_visual.parent)
        or Game:hasInvulnerability() or self.custom_grazed[hazard] then
        return
    end
    self.custom_grazed[hazard] = true
    Game:giveTension(0.6 * (self.graze_tp_factor or 1))
    Assets.playSound("graze")

    if self.graze_sprite then
        self.graze_sprite.timer = 1 / 3
        self.graze_sprite.visible = true
    end
end

function CyanSoul:onRemove(parent)
    self.patience_held = false
    self:stopChargeSound()
    if self.spin_visual and self.spin_visual.parent then self.spin_visual:remove() end
    self.sprite.rotation = 0
    if self.aqua_circle then self.aqua_circle:shrink() end
    super.onRemove(self, parent)
end

return CyanSoul
