local Rain, super = Class(Wave)

function Rain:onStart()
    self.time = 8
    self.arena = Game.battle.arena
    self.fires = {}
    self.timer:everyInstant(.1,function()
        local fire = self:spawnBullet(
            "firebullet",
            SCREEN_WIDTH + self.arena.width + MathUtils.random(-self.arena.width, self.arena.width),
            -self.arena.height + MathUtils.random(-self.arena.height, self.arena.height),
            MathUtils.angle(SCREEN_WIDTH,0,self.arena.x,self.arena.y),
            MathUtils.random(8,10)
        )
        fire:setScale(3,3)
        if MathUtils.random() < 1/2 then
            fire.alpha = .5
            fire:setScale(2,2)
            fire.can_graze = false
            fire.disabled = true
            fire.physics.speed = MathUtils.random(6,8)
            fire:setLayer(BATTLE_LAYERS["below_arena"])
        end
        
        fire.destroy_on_hit = false
        fire.remove_offscreen = false
        table.insert(self.fires,fire)
        self.timer:after(1,function()
            fire.remove_offscreen = true
        end)
    end)
end

function Rain:update()
    -- Code here gets called every frame
    for i, v in pairs(self.fires) do
        v.physics.speed = v.physics.speed + (DT*2)
    end
    super.update(self)
end

return Rain