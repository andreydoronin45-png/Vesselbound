local Flood, super = Class(Wave)

function Flood:init()
    super.init(self)
    self.time = 10
    self.arena_width = 200
end

function Flood:onStart()
    self.arena = Game.battle.arena
    self.fires = {}
    local fireCount = 8
    local Column = 6
    local min = -40
    local max = self.arena.width+40

    for y = 0, Column-1 do
        local fires = {}
        for x = 0, fireCount do
            local value = min + (x / fireCount) * (max - min)
            local _flame = self:spawnBulletTo(
                self.arena.mask,
                "firebullet",
                value,
                self.arena.height + (y*25) + 10
            )
            _flame.destroy_on_hit = false
            _flame:setScale(2,2)
            _flame.siner = 0
            _flame.physics.speed_y = -1/3
            table.insert(fires,_flame)
        end
        --[[
        local side = 1
        if (y+1) % 2 == 0 then
            side = -side
        end]]
        table.insert(self.fires, fires)
    end

    self.flames = {}

    self.timer:everyInstant(1,function()
        local randX = MathUtils.random(0,self.arena.width)
        local randSpeed = MathUtils.random(-1,-2)
        for y = 0, 2 do
            
            local _flame = self:spawnBulletTo(
                self.arena.mask,
                "firebullet",
                randX,
                self.arena.height + 10 + (y*20)
            )
            _flame.siner = 0 - (y*30)
            _flame.ogX = randX
            _flame.physics.speed_y = randSpeed
            table.insert(self.flames,_flame)
        end
    end)
end



function Flood:update()

    
    super.update(self)
    for i, v in pairs(self.fires) do
        local side = 1
        if (i) % 2 == 0 then
            side = -side
        end
        for _, flame in pairs(v) do
            flame.physics.speed_x = (math.sin(flame.siner/3)) * side
            flame.siner = flame.siner + DTMULT

        end
    end

    for _, fire in pairs(self.flames) do
        fire.siner = fire.siner + DTMULT
        fire.x = fire.ogX + math.sin(fire.siner/5) * 30

    end
end

return Flood