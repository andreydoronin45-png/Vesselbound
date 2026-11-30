local character, super = Class(PartyMember, "seth")



function character:init()
    super.init(self)

    
    self.name = "Seth"

    
    self:setActor("seth")
    
    

    
    self.level = Game.chapter
    
    self.title = "Tactician\nknows the best\nstrategy."

    
    self.soul_priority = 1
    
    self.soul_color = {1, 0, 0}

    
    self.has_act = false
    self.has_spells = true

    
    self.has_xact = true
    
    self.xact_name = "Se-Action"
    self:addSpell("pacify")
    self:addSpell("knowledge")
    self:addSpell("jolt_danger")
    self:addSpell("perseverance")

    
    if Game.chapter == 1 then
        self.health = 70
    elseif Game.chapter == 2 then
        self.health = 100
    elseif Game.chapter == 3 then
        self.health = 140
    elseif Game.chapter == 4 then
        self.health = 180
    elseif Game.chapter >= 5 then
        self.health = 210
    end

    
    if Game.chapter == 1 then
        self.stats = {
            health = 90,
            attack = 9,
            defense = 2,
            magic = 6
        }
    elseif Game.chapter == 2 then
        self.stats = {
            health = 100,
            attack = 10,
            defense = 2,
            magic = 8
        }
    elseif Game.chapter == 3 then
        self.stats = {
            health = 120,
            attack = 12,
            defense = 2,
            magic = 19
        }
    elseif Game.chapter == 4 then
        self.stats = {
            health = 160,
            attack = 13,
            defense = 2,
            magic = 13
        }
    elseif Game.chapter >= 5 then
        self.stats = {
            health = 210,
            attack = 13,
            defense = 2,
            magic = 13
        }
    end

    
    if Game.chapter == 1 then
        self.max_stats = {
            health = 70
        }
    elseif Game.chapter == 2 then
        self.max_stats = {
            health = 140
        }
    elseif Game.chapter == 3 then
        self.max_stats = {
            health = 166,
            attack = 16
        }
    elseif Game.chapter == 4 then
        self.max_stats = {
            health = 210,
            attack = 16
        }
    elseif Game.chapter >= 5 then
        self.max_stats = {
            health = 244,
            attack = 16
        }
    end

    
    self.stronger_absent = {"green", "aqua", "orange"}

    
    self.weapon_icon = "ui/menu/equip/book"

    
    self:setWeapon("firm_book")
    self:setArmor(1,"sethspecs")

    

   

    
    self.color = {175/255, 0, 255/255}
    
    self.dmg_color = {200/255, 0, 255/255}
    
    self.attack_bar_color = {200/255, 0, 255/255}
    
    self.attack_box_color = {175/255, 0, 255/255}
    
    self.xact_color = {175/255, 0.2, 255/255}

    
    self.menu_icon = "party/seth/head"
    
    self.head_icons = "party/seth/icon"
    
    self.name_sprite = "party/seth/name"

    
    self.attack_sprite = "effects/attack/slam"
    
    self.attack_sound = "snd_seth_wallet"
    
    self.attack_pitch = 1

    
    self.battle_offset = {2, 1}
    
    self.head_icon_offset = nil
    
    self.menu_icon_offset = nil

    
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

        love.graphics.print("Knowledge", x, y, 0, 0.8, 1)
        love.graphics.print("100", x+130, y)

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
    sethspecs = "Glasses of a true Tactician!",
    greenapron = "These are comfortable",
    yellowhat = "More power to me"
}
end

return character
