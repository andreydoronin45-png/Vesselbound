local Fire, super = Class(Wave)

function Fire:init()
    super.init(self)
    self.arena_height = 142 + (142/4)
end

function Fire:onStart()
    self.time =8
    self.arena = Game.battle.arena
    self.fires = {}

    self.siner = 0
    self.made = MathUtils.randomInt(3) + 1
    self.side = (MathUtils.randomInt(1)*2) - 1

    self.spawn_timer = 0
end

function Fire:update()
    super.update(self)

    self.spawn_timer = self.spawn_timer + DTMULT

    
    if self.spawn_timer >= 5 then
        local _flame = self:spawnBullet(
            "firebullet",
            self.arena.x,
            self.arena:getTop()
        )

        _flame.siner = self.siner;
        _flame.physics.gravity = 0.15;
        _flame.dir = self.side;
        _flame.maxy = self.arena:getBottom() - 5;
        _flame.done = false
        self.made = self.made - 1
        table.insert(self.fires,_flame)

        if self.made <= 0 then
            self.made = MathUtils.randomInt(3) + 1
            self.side = -self.side
        end

        

        self.spawn_timer = 0
    end

   
    for _, flame in pairs(self.fires) do
        flame.physics.speed_x = math.sin(flame.siner / 10) * flame.dir * 3
        flame.siner = flame.siner + DTMULT
        if flame.y >= flame.maxy and not flame.done then
            flame.physics.gravity = 0
            flame.physics.speed_y = 0

            flame.can_graze = false
            flame.done = true
            
            self.timer:after(2,function()
                self.timer:tween(1,flame,{alpha = 0},"linear",function()
                    flame:remove()
                end)
            end)
        end
    end

    self.siner = self.siner + DTMULT
end

return Fire

--[[
    scr_bullet_init();
    image_speed = 0.5;
    siner = 0;
    maxy = 300;
    dir = 1;
    direction = 0;
    paused = false;
    fake_speed = 0;

    hspeed = sin(siner / 10) * dir * 3;
    siner++;

    if (gravity != 0 && y > maxy)
    {
        y = maxy;
        vspeed = 0;
        gravity = 0;
    }

]]

--[[
    if (init == 1)
    {
        siner = 0;
        init = 2;
        made = irandom(3) + 1;
        side = randomsign();
    }
    
    if (btimer >= (5 * ratio))
    {
        var _flame = scr_childbullet(lerp(minx, maxx, 0.5), miny, obj_toriel_fire_bullet);
        _flame.siner = siner;
        _flame.gravity = 0.15;
        _flame.dir = side;
        _flame.maxy = maxy - 8;
        made--;
        
        if (made == 0)
        {
            made = irandom(3) + 1;
            side = -side;
        }
        
        btimer = 0;
    }
    
    siner++;
]]