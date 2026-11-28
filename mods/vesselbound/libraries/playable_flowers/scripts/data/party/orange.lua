local character, super = Class(PartyMember, "orange")

function character:init()
    super.init(self)

    -- Display name
    self.name = "Orange"

    -- Actor (handles overworld/battle sprites)
    self:setActor("orange")
    --self:setLightActor("Vessel_lw")
    --self:setDarkTransitionActor("kris_dark_transition")

    -- Display level (saved to the save file)
    self.level = Game.chapter
    -- Default title / class (saved to the save file)
    self.title = "Fighter\nFed and ready\nto punch"

    -- Determines which character the soul comes from (higher number = higher priority)
    self.soul_priority = 1
    -- The color of this character's soul (optional, defaults to red)
    self.soul_color = {255/255, 155/255, 75/255}

    -- Whether the party member can act / use spells
    self.has_act = false
    self.has_spells = true

    -- Whether the party member can use their X-Action
    self.has_xact = true
    -- X-Action name (displayed in this character's spell menu)
    self.xact_name = "O-Action"
    self:addSpell("knockout")
    self:addSpell("furious_knuckle")

    -- Current health (saved to the save file)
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

    -- Base stats (saved to the save file)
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

    -- Max stats from level-ups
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

    -- Party members which will also get stronger when this character gets stronger, even if they're not in the party
    self.stronger_absent = {"seth","green", "aqua"}

    -- Weapon icon in equip menu
    self.weapon_icon = "ui/menu/equip/glove"

    -- Equipment (saved to the save file)
    self:setWeapon("boxing_gloves")
    self:setArmor(1,"manly_bandana")

    -- Default light world equipment item IDs (saves current equipment)

   -- self.lw_armor_default = "light/bandage"

    -- Character color (for action box outline and hp bar)
    self.color = {255/255, 155/255, 75/255}
    -- Damage color (for the number when attacking enemies) (defaults to the main color)
    self.dmg_color = {255/255, 155/255, 75/255}
    -- Attack bar color (for the target bar used in attack mode) (defaults to the main color)
    self.attack_bar_color = {255/255, 155/255, 75/255}
    -- Attack box color (for the attack area in attack mode) (defaults to darkened main color)
    self.attack_box_color = {255/255, 155/255, 75/255}
    -- X-Action color (for the color of X-Action menu items) (defaults to the main color)
    self.xact_color = {255/255, 155/255, 75/255}

    -- Head icon in the equip / power menu
    self.menu_icon = "party/orange/head"
    -- Path to head icons used in battle
    self.head_icons = "party/orange/icon"
    -- Name sprite
    self.name_sprite = "party/orange/name"

    -- Effect shown above enemy after attacking it
    self.attack_sprite = "effects/attack/punch"
    -- Sound played when this character attacks
    self.attack_sound = "snd_orange_final"
    -- Pitch of the attack sound
    self.attack_pitch = 1.15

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
    sethspecs = "Nerd power!",
    greenapron = "I am green now!",
}
end

return character
