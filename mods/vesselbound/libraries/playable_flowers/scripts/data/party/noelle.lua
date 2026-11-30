local character, super = Class(PartyMember, "noelle")

function character:init()
    super.init(self)

    
    self.name = "Noelle"

    
    self:setActor("noelle")
    self:setLightActor("noelle_lw")

    
    self.level = Game.chapter
    
    if Game.chapter <= 4 then
        self.title = "Snowcaster\nMight be able to\nuse some cool moves."
    elseif Game.chapter >= 5 then
        self.title = "Mistletoe\nThings got\nserious today."
    end

    
    self.soul_priority = 1
    
    self.soul_color = {1, 0, 0}

    
    self.has_act = false
    self.has_spells = true

    
    self.has_xact = true
    
    self.xact_name = "N-Action"

    
    self:addSpell("heal_prayer")
    self:addSpell("sleep_mist")
    self:addSpell("ice_shock")

    
    self.health = 200 

    
    self.stats = {
        health = 200,
        attack = 5,
        defense = 3,
        magic = 20
    }

    
    self.max_stats = {
        health = 999
    }

    
    self.stronger_absent = {}

    
    self.weapon_icon = "ui/menu/equip/ring"

    
    self:setWeapon("snowring")
    self:setArmor(1, "silver_watch")
    if Game.chapter >= 2 then
        self:setArmor(2, "royalpin")
    end

    
    self.lw_weapon_default = "light/pencil"
    self.lw_armor_default = "light/bandage"

    
    self.color = {1, 1, 0}
    
    self.dmg_color = {1, 1, 0.3}
    
    self.attack_bar_color = {1, 1, 153/255}
    
    self.attack_box_color = {1, 1, 0}
    
    self.xact_color = {1, 1, 0.5}

    
    self.menu_icon = "party/noelle/head"
    
    self.head_icons = "party/noelle/icon"
    
    self.name_sprite = "party/noelle/name"

    
    self.attack_sprite = "effects/attack/slap_n"
    
    self.attack_sound = "laz_c"
    
    self.attack_pitch = 1.5

    
    self.battle_offset = {0, 0}
    
    self.head_icon_offset = nil
    
    self.menu_icon_offset = nil

    
    self.gameover_message = nil

    
    self.flags = {
        ["iceshocks_used"] = 0,
        ["boldness"] = (Game.chapter >= 2 and 100 or -12),
        ["weird"] = false
    }
end

function character:getTitle()
    local actor = self:getActor()
    if self:checkWeapon("thornring") then
        actor.weirder = true
        return "LV" .. self:getLevel() .. " Ice Trancer\nReceives pain to\nbecome stronger."
    elseif self:getFlag("iceshocks_used", 0) > 0 then
        actor.weirder = false
        return "LV" .. self:getLevel() .. " Frostmancer\nFreezes the enemy."
    else
        actor.weirder = false
        return super.getTitle(self)
    end
    
end

function character:onLevelUp(level)
    self:increaseStat("health", 4)
    if level % 4 == 0 then
        self:increaseStat("attack", 1)
        self:increaseStat("magic", 1)
    end
end

function character:drawPowerStat(index, x, y, menu)
    if index == 1 then
        local icon = Assets.getTexture("ui/menu/icon/snow")
        Draw.draw(icon, x-26, y+6, 0, 2, 2)
        love.graphics.print("Coldness", x, y)
        local coldness = MathUtils.clamp(47 + (self:getFlag("iceshocks_used", 0) * 7), 47, 100)
        love.graphics.print(coldness, x+130, y)
        return true
    elseif index == 2 then
        local icon = Assets.getTexture("ui/menu/icon/exclamation")
        Draw.draw(icon, x-26, y+6, 0, 2, 2)
        love.graphics.print("Boldness", x, y, 0, 0.8, 1)
        love.graphics.print(self:getFlag("boldness", -12), x+130, y)
        return true
    elseif index == 3 then
        local icon = Assets.getTexture("ui/menu/icon/fire")
        Draw.draw(icon, x-26, y+6, 0, 2, 2)
        love.graphics.print("Guts:", x, y)
        return true
    end
end

return character
