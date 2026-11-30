local character, super = Class(PartyMember, "orange")

function character:init()
    super.init(self)

    
    self.name = "Orange"

    
    self:setActor("orange")
    
    

    
    self.level = Game.chapter
    
    self.title = "Fighter\nFed and ready\nto punch"

    
    self.soul_priority = 1
    
    self.soul_color = {255/255, 155/255, 75/255}

    
    self.has_act = false
    self.has_spells = true

    
    self.has_xact = true
    
    self.xact_name = "O-Action"
    self:addSpell("knockout")
    self:addSpell("furious_knuckle")

    
    if Game.chapter == 1 then
        self.health = 60
    elseif Game.chapter == 2 then
        self.health = 90
    elseif Game.chapter == 3 then
        self.health = 120
    elseif Game.chapter == 4 then
        self.health = 140
    elseif Game.chapter >= 5 then
        self.health = 180
    end

    
    if Game.chapter == 1 then
        self.stats = {
            health = 60,
            attack = 12,
            defense = 1,
            magic = 1
        }
    elseif Game.chapter == 2 then
        self.stats = {
            health = 90,
            attack = 14,
            defense = 2,
            magic = 1
        }
    elseif Game.chapter == 3 then
        self.stats = {
            health = 120,
            attack = 16,
            defense = 2,
            magic = 2
        }
    elseif Game.chapter == 4 then
        self.stats = {
            health = 140,
            attack = 18,
            defense = 2,
            magic = 3
        }
    elseif Game.chapter >= 5 then
        self.stats = {
            health = 180,
            attack = 22,
            defense = 2,
            magic = 3
        }
    end

    
    if Game.chapter == 1 then
        self.max_stats = {
            health = 100
        }
    elseif Game.chapter == 2 then
        self.max_stats = {
            health = 130
        }
    elseif Game.chapter == 3 then
        self.max_stats = {
            health = 170,
            attack = 23
        }
    elseif Game.chapter == 4 then
        self.max_stats = {
            health = 200,
            attack = 26
        }
    elseif Game.chapter >= 5 then
        self.max_stats = {
            health = 235,
            attack = 30
        }
    end

    
    self.stronger_absent = {"seth","green", "aqua"}

    
    self.weapon_icon = "ui/menu/equip/glove"

    
    self:setWeapon("boxing_gloves")
    self:setArmor(1,"manly_bandana")

    

   

    
    self.color = {255/255, 155/255, 75/255}
    
    self.dmg_color = {255/255, 155/255, 75/255}
    
    self.attack_bar_color = {255/255, 155/255, 75/255}
    
    self.attack_box_color = {255/255, 155/255, 75/255}
    
    self.xact_color = {255/255, 155/255, 75/255}

    
    self.menu_icon = "party/orange/head"
    
    self.head_icons = "party/orange/icon"
    
    self.name_sprite = "party/orange/name"

    
    self.attack_sprite = "effects/attack/punch"
    
    self.attack_sound = "snd_orange_final"
    
    self.attack_pitch = 1.15

    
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

        love.graphics.print("Fed", x, y, 0, 0.8, 1)
        love.graphics.print("yes", x+130, y)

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
    sethspecs = "Nerd power!",
    greenapron = "I am green now!",
}
end

return character
