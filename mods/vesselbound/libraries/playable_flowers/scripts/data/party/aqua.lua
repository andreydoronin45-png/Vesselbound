local character, super = Class(PartyMember, "aqua")



function character:init()
    super.init(self)

    
    self.name = "Aqua"

    
    self:setActor("aqua")
    
    

    
    self.level = Game.chapter
    
    self.title = "Rascal\nFun is Infinite\nwith her around."

    
    self.soul_priority = 1
    
    self.soul_color = {1, 0, 0}

    
    self.has_act = true
    self.has_spells = false

    
    self.has_xact = true
    
    self.xact_name = "A-Action"
    self:addSpell("team_act")
    self:addSpell("patience")

    
    if Game.chapter == 1 then
        self.health = 90
    elseif Game.chapter == 2 then
        self.health = 120
    elseif Game.chapter == 3 then
        self.health = 160
    elseif Game.chapter == 4 then
        self.health = 200
    elseif Game.chapter >= 5 then
        self.health = 230
    end

     
    if Game.chapter == 1 then
        self.stats = {
            health = 90,
            attack = 10,
            defense = 2,
            magic = 0
        }
    elseif Game.chapter == 2 then
        self.stats = {
            health = 120,
            attack = 12,
            defense = 2,
            magic = 0
        }
    elseif Game.chapter == 3 then
        self.stats = {
            health = 160,
            attack = 14,
            defense = 2,
            magic = 0
        }
    elseif Game.chapter == 4 then
        self.stats = {
            health = 200,
            attack = 17,
            defense = 2,
            magic = 0
        }
    elseif Game.chapter >= 5 then
        self.stats = {
            health = 230,
            attack = 17,
            defense = 2,
            magic = 0
        }
    end

    
    if Game.chapter == 1 then
        self.max_stats = {
            health = 120
        }
    elseif Game.chapter == 2 then
        self.max_stats = {
            health = 160
        }
    elseif Game.chapter == 3 then
        self.max_stats = {
            health = 200,
            attack = 16
        }
    elseif Game.chapter == 4 then
        self.max_stats = {
            health = 240,
            attack = 19
        }
    elseif Game.chapter >= 5 then
        self.max_stats = {
            health = 280,
            attack = 19
        }
    end

    
    self.stronger_absent = {"seth", "orange", "green"}

    
    self.weapon_icon = "ui/menu/equip/knife"

    
    self:setWeapon("aquaknife")
    self:setArmor(1,"twinribbon")

    

   

    
    self.color = {0, 215/255, 255/255}
    
    self.dmg_color = {50/255, 200/255, 255/255}
    
    self.attack_bar_color = {0, 215/255, 225/255}
    
    self.attack_box_color = {0, 200/255, 255/255}
    
    self.xact_color = {30/255, 200/255, 255/255}

    
    self.menu_icon = "party/aqua/head"
    
    self.head_icons = "party/aqua/icon"
    
    self.name_sprite = "party/aqua/name"

    
    self.attack_sprite = "effects/attack/cut_aqua"
    
    self.attack_sound = "laz_c"
    
    self.attack_pitch = 1.25

    
    self.battle_offset = {0,0}
    
    self.head_icon_offset = nil
    
    self.menu_icon_offset = {1,0}

    
    self.gameover_message = nil
    self.item_reactions = { }
end

function character:onLevelUp(level)
    self:increaseStat("health", 2)
    if level % 10 == 0 then
        self:increaseStat("attack", 1)
    end
end

function character:drawPowerStat(index, x, y, menu)
    if index == 1 then
        
        local icon = Assets.getTexture("ui/menu/icon/magic")
        love.graphics.draw(icon, x-26, y+6, 0, 2, 2)

        love.graphics.print("Mischief", x, y, 0, 0.8, 1)
        love.graphics.print("∞", x+128, y)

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


function character:getReaction(item, user)
    if user.id ~= self.id then 
        return super.getReaction(self, item, user)
    end

    if not self.item_reactions or next(self.item_reactions) == nil then
        self:define_reaction()
    end
    
    if item and item.id and self.item_reactions then
        local reaction = self.item_reactions[item.id]
        if reaction then
            return reaction
        end
    end

    return super.getReaction(self, item, user)
end



function character:define_reaction(item)
    self.item_reactions = {
    sethspecs = "Uuu..I am Seth now!",
    greenapron = "Cakes Cakes Cakes!",
    aquaknife = "i keep many of these!",
    blackshard = "Uuu.. can i have this??",
}
end

return character
