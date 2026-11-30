local MeatBG, super = Class(Object, "meat_bg")

function MeatBG:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.layer = BATTLE_LAYERS["background"]

    self.timer = 0
    self.alpha_gain = 0
    self.is_fading_out = false 

    self.bg1 = Sprite("backgrounds/IMAGE_DEPTH_EXTEND_MONO_SEAMLESS_POW2", 0, 0)
    self.bg1:setScale(2, 2)
    self.bg1.wrap_texture_x = true
    self.bg1.wrap_texture_y = true
    self.bg1.alpha = 0
    self.bg1.color = { 1, 0, 0 }
    self.bg1.blend_mode = "add"
    self.bg1.physics.speed_x = -1.25
    self.bg1.physics.speed_y =  0.9
    self.bg1:setLayer(BATTLE_LAYERS["background"] + 1)
    Game.battle:addChild(self.bg1)

    self.bg2 = Sprite("backgrounds/IMAGE_DEPTH_EXTEND_MONO_SEAMLESS_BRIGHTER", 0, 0)
    self.bg2:setScale(2, 2)
    self.bg2.wrap_texture_x = true
    self.bg2.wrap_texture_y = true
    self.bg2.alpha = 0
    self.bg2.color = { 1, 0, 0 }
    self.bg2.blend_mode = "add"
    self.bg2.physics.speed_x =  0.8
    self.bg2.physics.speed_y = -0.6
    self.bg2:setLayer(BATTLE_LAYERS["background"] + 2)
    Game.battle:addChild(self.bg2)
end


function MeatBG:update()
    super.update(self)

    self.timer = self.timer + DTMULT

    if self.is_fading_out then
        self.alpha_gain = Utils.approach(self.alpha_gain, 0, 0.03 * DTMULT)
        
        if self.alpha_gain <= 0 then
            super.remove(self)
            return
        end
    else
        self.alpha_gain = Utils.approach(self.alpha_gain, 1, 0.03 * DTMULT)
    end

    if self.bg1 then
        self.bg1.alpha = 0.6 * self.alpha_gain
    end

    if self.bg2 then
        self.bg2.alpha = 0.5 * self.alpha_gain
    end
end

function MeatBG:draw()
    super.draw(self)

    Draw.setColor(0, 0, 0, self.alpha_gain)
    love.graphics.rectangle(
        "fill",
        -100, -100,
        SCREEN_WIDTH + 200, SCREEN_HEIGHT + 200
    )
end

return MeatBG