local eye_fade_area_denial, super = Class(Bullet)

function eye_fade_area_denial:init(x, y)
    super.init(self, x, y, "bullets/darkspace/spr_blown_bullet_eye")



    self.damage = 120
    self:setScale(0, 0)
    self.alpha = 1
end

function eye_fade_area_denial:onAdd(parent)
    super.onAdd(self, parent)

    Game.battle.timer:tween(Utils.random(0.1, 0.4), self, { scale_x = 1, scale_y = 1, alpha = 1 }, "in-quint", function()
        self:fadeOutAndRemove(0.3)
    end)



end

return eye_fade_area_denial
