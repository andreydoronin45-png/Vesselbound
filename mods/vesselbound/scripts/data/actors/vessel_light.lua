local actor, super = Class(Actor, "vessel_light")

function actor:onSpriteInit(sprite)
    self.data = {}
    self.data.head = Game:getFlag("head", 3)
    self.data.legs = Game:getFlag("legs", 0)
    self.data.torso = Game:getFlag("torso", 3)
    sprite.alpha = 0
    if not Game:isLight() then
        sprite:addFX(OutlineFX())
    end
end

function actor:init()
    super.init(self)
    self.name = Game and Game.save_name or "Vessel"
    self.width = 19
    self.height = 37
    self.hitbox = {0, 25, 19, 14}
    self.soul_offset = {10, 24}

    self.color = {1, 1, 1}
    self.path = "party/vessel/dark"
    self.default = "walk"

    self.voice = nil
    self.portrait_path = nil
    self.portrait_offset = nil
    self.can_blush = false

    self.mirror_sprites = {
        ["walk/down"] = "walk/up",
        ["walk/up"] = "walk/down",
        ["walk/left"] = "walk/left",
        ["walk/right"] = "walk/right",
    }

    self.offsets = {
        ["walk/left"] = {0, 0},
        ["walk/right"] = {0, 0},
        ["walk/up"] = {0, 0},
        ["walk/down"] = {0, 0},
        ["walk_blush/down"] = {0, 0},
        ["slide"] = {0, 0},
    }

    self.data = {}
    self.data.head = Game:getFlag("head", 3)
    self.data.legs = Game:getFlag("legs", 0)
    self.data.torso = Game:getFlag("torso", 3)
end

function actor:createSprite()
    return VesselActor(self, self.data)
end

function actor:getName()
    return (Game and Game.save_name and Game.save_name ~= "") and Game.save_name:sub(1, 6) or "Vessel"
end

return actor
