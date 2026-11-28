local character, super = Class(PartyMember, "seth")



function character:init()
    super.init(self)

    -- Display name
    self.name = "Seth"

    -- Actor (handles overworld/battle sprites)
    self:setActor("seth")
    --self:setLightActor("Vessel_lw")
    --self:setDarkTransitionActor("kris_dark_transition")

    -- Display level (saved to the save file)
    self.level = Game.chapter
    -- Default title / class (saved to the save file)
    self.title = "Tactician\nknows the best\nstrategy."

    -- Determines which character the soul comes from (higher number = higher priority)
    self.soul_priority = 1
    -- The color of this character's soul (optional, defaults to red)
    self.soul_color = {1, 0, 0}

    -- Whether the party member can act / use spells
    self.has_act = false
    self.has_spells = true

    -- Whether the party member can use their X-Action
    self.has_xact = true
    -- X-Action name (displayed in this character's spell menu)
    self.xact_name = "Se-Action"
    self:addSpell("pacify")
    self:addSpell("knowledge")
    self:addSpell("jolt_danger")
    self:addSpell("perseverance")

    -- Current health (saved to the save file)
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

    -- Base stats (saved to the save file)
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

    -- Max stats from level-ups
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

    -- Party members which will also get stronger when this character gets stronger, even if they're not in the party
    self.stronger_absent = {"green", "aqua", "orange"}

    -- Weapon icon in equip menu
    self.weapon_icon = "ui/menu/equip/book"

    -- Equipment (saved to the save file)
    self:setWeapon("firm_book")
    self:setArmor(1,"sethspecs")

    -- Default light world equipment item IDs (saves current equipment)

   -- self.lw_armor_default = "light/bandage"

    -- Character color (for action box outline and hp bar)
    self.color = {175/255, 0, 255/255}
    -- Damage color (for the number when attacking enemies) (defaults to the main color)
    self.dmg_color = {200/255, 0, 255/255}
    -- Attack bar color (for the target bar used in attack mode) (defaults to the main color)
    self.attack_bar_color = {200/255, 0, 255/255}
    -- Attack box color (for the attack area in attack mode) (defaults to darkened main color)
    self.attack_box_color = {175/255, 0, 255/255}
    -- X-Action color (for the color of X-Action menu items) (defaults to the main color)
    self.xact_color = {175/255, 0.2, 255/255}

    -- Head icon in the equip / power menu
    self.menu_icon = "party/seth/head"
    -- Path to head icons used in battle
    self.head_icons = "party/seth/icon"
    -- Name sprite
    self.name_sprite = "party/seth/name"

    -- Effect shown above enemy after attacking it
    self.attack_sprite = "effects/attack/slam"
    -- Sound played when this character attacks
    self.attack_sound = "snd_seth_wallet"
    -- Pitch of the attack sound
    self.attack_pitch = 1

    -- Battle position offset (optional)
    self.battle_offset = {2, 1}
    -- Head icon position offset (optional)
    self.head_icon_offset = nil
    -- Menu icon position offset (optional)
    self.menu_icon_offset = nil

    -- Message shown on gameover (optional)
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
    if user.id ~= self.id then --only react if you are the one equipping it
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

----Items Section

function character:define_reaction(item)
    self.item_reactions = {
    sethspecs = "Glasses of a true Tactician!",
    greenapron = "These are comfortable",
    yellowhat = "More power to me"
}
end

return character
