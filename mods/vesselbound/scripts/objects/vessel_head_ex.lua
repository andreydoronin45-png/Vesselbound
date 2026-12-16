local vessel_head_ex, super = Class(Object)

function vessel_head_ex:init(vessel, data)
    super.init(self)
    self.vessel = vessel

    if Game:isLight() then
    self.head_sprite = Sprite("party/vessel/light/exheads/"..data.head.."/"..self.vessel.sprite_options[1])
    self:addChild(self.head_sprite)
    self.head_path = "party/vessel/light/exheads/"..data.head.."/"
    else
    self.head_sprite = Sprite("party/vessel/dark/exheads/"..data.head.."/"..self.vessel.sprite_options[1])
    self:addChild(self.head_sprite)
    self.head_path = "party/vessel/dark/exheads/"..data.head.."/"
    end
    self.offsets = {
        ["walk/down"] = {0, 0},
        ["walk/left"] = {0, 0},
        ["walk/right"] = {0, 0},
        ["walk/up"] = {0, 0},
        ["slide"] = {0, 0}
    }
end

function vessel_head_ex:part_set(head, name, frame, walk)

        if head[name] == 1 then
            head:setSprite(self.head_path .. name)
        else
            local number = (frame - 1) % head[name] + 1 
            if number == 3 and walk == "walk" then number = 1 end
            head:setSprite(self.head_path .. name .. "_" .. number)
        end
end

function vessel_head_ex:update_part()
    local spr = self.vessel.sprite_options[1]
    local walk = self.vessel.sprite_options[3]
    local head = self.head_sprite

    local frame = tonumber(spr:match("_(%d+)")) -- Extract the frame number
    local name = spr:match("^(.*)_") or spr

    if walk == "walk" then
        if frame then
            head:setSprite(self.head_path .. name) -- Set sprite based on direction
            head.x, head.y = self.offsets[name][1], 1 - (frame % 2) + self.offsets[name][2] -- This is the part that moves the head up and down
        end
    else
        if head[name] then
            if head[name] == 1 then
                head:setSprite(self.head_path .. name)
            else
                local number = (frame - 1) % head[name] + 1 -- Loop back around if frame exceeds head[name]

                head:setSprite(self.head_path .. name .. "_" .. number)
            end
        else
            local frames = Assets.getFrames(self.head_path .. name)
            if frames then
                head[name] = #frames
            else
                head[name] = 1
            end
            self:part_set(head, name, frame, walk)
        end

        local offset = self.offsets[name] or {0, 0}
        head.x, head.y = offset[1], offset[2]
    end    
end

return vessel_head_ex