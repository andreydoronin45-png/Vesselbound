local Knight, super = Class(EnemyBattler)

function Knight:init()
    super.init(self)
    self.name = "Kris"
    self:setActor("knight_kris")
    self:setAnimation("battle/idle")


    for _, sprite in ipairs({self.sprite, self.overlay_sprite}) do
        sprite.flip_x = true
    end
    self.float_time = 0
    self.float_base_y = -11

    self.max_health = 7400
    self.health = self.max_health
    self.tired_percentage = -1
    self.attack = 25
    self.defense = 25
    self.money = 100
    self.spare_points = 20
    self.waves = {"knight_explosion_slashes"}
    self.check = "AT 74 DF 25\n* Kris's soulless body, remade\n into a being of pure darkness."
    self.text = {"* The knight that makes\nwith blackened knife..."}


    for _, sprite in ipairs({self.sprite, self.overlay_sprite}) do
        if sprite then
            sprite:addFX(OutlineFX({242/255, 101/255, 34/255, 0.5},
                {thickness = 1}))
        end
    end
end

function Knight:update()
    super.update(self)
    self.float_time = self.float_time + DT
    local y = self.float_base_y + math.sin(self.float_time * 2.4) * 3
    self.sprite.y = y
    if self.overlay_sprite then self.overlay_sprite.y = y end

end

return Knight
