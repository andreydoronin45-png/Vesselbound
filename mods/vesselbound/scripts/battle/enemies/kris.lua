local Kris, super = Class(EnemyBattler)

function Kris:init()
    super.init(self)


    self.name = "Kris"

    self:setActor("kris")
    self:setAnimation("battle/idle")
    if self.sprite then
        self.sprite.flip_x = true
    end


    self.max_health = 450
    self.health = 450

    self.attack = 4

    self.defense = 0

    self.money = 100


    self.spare_points = 20


    self.waves = {
        "sword_swing_fatal"

    }


    self.dialogue = {
    }


    self.check = "AT 4 DF 0\n* A Cage without human soul\nand parts."


    self.text = {
        "* The Kris gives you a soulles\nsmile.",
        "* Smells like flesh.",
    }


end

function Kris:onAct(battler, name)


    return super.onAct(self, battler, name)
end

return Kris