local character, super = Class(PartyMember, "green")

function character:init()
    super.init(self)

    
    self.name = "Green"

    
    self:setActor("green")
    
    

    
    self.level = Game.chapter
    
    self.title = "Chef\nKeeps the\nparty healthy."

    
    self.soul_priority = 1
    
    self.soul_color = {1, 0, 0}

    
    self.has_act = false
    self.has_spells = true

    
    self.has_xact = true
    
    self.xact_name = "G-Action"
    
    self:addSpell("healing_egg")
    self:addSpell("pay_to_heal")
    self:addSpell("pay_time")

    
    if Game.chapter == 1 then
        self.health = 90
    elseif Game.chapter == 2 then
        self.health = 120
    elseif Game.chapter == 3 then
        self.health = 160
    elseif Game.chapter == 4 then
        self.health = 200
    elseif Game.chapter >= 5 then
        self.health = 240
    end

    
    if Game.chapter == 1 then
        self.stats = {
            health = 90,
            attack = 0,
            defense = 2,
            magic = 5
        }
    elseif Game.chapter == 2 then
        self.stats = {
            health = 120,
            attack = 0,
            defense = 2,
            magic = 6
        }
    elseif Game.chapter == 3 then
        self.stats = {
            health = 160,
            attack = 0,
            defense = 2,
            magic = 7
        }
    elseif Game.chapter == 4 then
        self.stats = {
            health = 200,
            attack = 1,
            defense = 2,
            magic = 8
        }
    elseif Game.chapter >= 5 then
        self.stats = {
            health = 240,
            attack = 1,
            defense = 2,
            magic = 9
        }
    end

    
    if Game.chapter == 1 then
        self.max_stats = {
            health = 90
        }
    elseif Game.chapter == 2 then
        self.max_stats = {
            health = 160
        }
    elseif Game.chapter == 3 then
        self.max_stats = {
            health = 186,
            attack = 5
        }
    elseif Game.chapter == 4 then
        self.max_stats = {
            health = 240,
            attack = 5
        }
    elseif Game.chapter >= 5 then
        self.max_stats = {
            health = 274,
            attack = 5
        }
    end

    
    self.stronger_absent = {"seth", "aqua", "orange"}

    
    self.weapon_icon = "ui/menu/equip/pan"

    
    self:setWeapon("frying_pan")
    self:setArmor(1,"greenapron")

    

   

    
    self.color = {130/255, 230/255, 130/255}
    
    self.dmg_color = {100/255, 230/255, 100/255}
    
    self.attack_bar_color = {130/255, 230/255, 130/255}
    
    self.attack_box_color = {130/255, 230/255, 130/255}
    
    self.xact_color = {130/255, 230/255, 130/255}

    
    self.menu_icon = "party/green/head"
    
    self.head_icons = "party/green/icon"
    
    self.name_sprite = "party/green/name"

    
    self.attack_sprite = "effects/attack/slap_r"
    
    self.attack_sound = "snd_pan_hit"
    
    self.attack_pitch = 1.15

    
    self.battle_offset = {2, 1}
    
    self.head_icon_offset = {0,0}
    
    self.menu_icon_offset = nil

    
    self.gameover_message = nil
end

function character:onLevelUp(level)
    self:increaseStat("health", 2)
    if level % 10 == 0 then
        self:increaseStat("attack", 1)
    end
end



function character:drawPowerStat(index, x, y, menu)
    if index == 1 then
        
        local icon = Assets.getTexture("ui/menu/icon/downb")
        love.graphics.draw(icon, x-26, y+6, 0, 2, 2)

        love.graphics.print("Owed", x, y, 0, 0.8, 1)
        love.graphics.print("5$", x+130, y)

        return true

    elseif index == 3 then
        local icon = Assets.getTexture("ui/menu/icon/fire")
        love.graphics.draw(icon, x-26, y+6, 0, 2, 2)
        love.graphics.print("Guts:", x, y)

        love.graphics.draw(icon, x+90, y+6, 0, 2, 2)
        love.graphics.draw(icon, x+110, y+6, 0, 2, 2)
        love.graphics.draw(icon, x+130, y+6, 0, 2, 2)
        return true
    end
end

return character
