local character, super = Class(PartyMember, "green")

function character:init()
    super.init(self)

    -- Display name
    self.name = "Green"

    -- Actor (handles overworld/battle sprites)
    self:setActor("green")
    --self:setLightActor("Vessel_lw")
    --self:setDarkTransitionActor("kris_dark_transition")

    -- Display level (saved to the save file)
    self.level = Game.chapter
    -- Default title / class (saved to the save file)
    self.title = "Chef\nKeeps the\nparty healthy."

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
    self.xact_name = "G-Action"
    --self:addSpell("pacify")
    self:addSpell("healing_egg")
    self:addSpell("pay_to_heal")
    self:addSpell("pay_time")

    -- Current health (saved to the save file)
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

    -- Base stats (saved to the save file)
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

    -- Max stats from level-ups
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

    -- Party members which will also get stronger when this character gets stronger, even if they're not in the party
    self.stronger_absent = {"seth", "aqua", "orange"}

    -- Weapon icon in equip menu
    self.weapon_icon = "ui/menu/equip/pan"

    -- Equipment (saved to the save file)
    self:setWeapon("frying_pan")
    self:setArmor(1,"greenapron")

    -- Default light world equipment item IDs (saves current equipment)

   -- self.lw_armor_default = "light/bandage"

    -- Character color (for action box outline and hp bar)
    self.color = {130/255, 230/255, 130/255}
    -- Damage color (for the number when attacking enemies) (defaults to the main color)
    self.dmg_color = {100/255, 230/255, 100/255}
    -- Attack bar color (for the target bar used in attack mode) (defaults to the main color)
    self.attack_bar_color = {130/255, 230/255, 130/255}
    -- Attack box color (for the attack area in attack mode) (defaults to darkened main color)
    self.attack_box_color = {130/255, 230/255, 130/255}
    -- X-Action color (for the color of X-Action menu items) (defaults to the main color)
    self.xact_color = {130/255, 230/255, 130/255}

    -- Head icon in the equip / power menu
    self.menu_icon = "party/green/head"
    -- Path to head icons used in battle
    self.head_icons = "party/green/icon"
    -- Name sprite
    self.name_sprite = "party/green/name"

    -- Effect shown above enemy after attacking it
    self.attack_sprite = "effects/attack/slap_r"
    -- Sound played when this character attacks
    self.attack_sound = "snd_pan_hit"
    -- Pitch of the attack sound
    self.attack_pitch = 1.15

    -- Battle position offset (optional)
    self.battle_offset = {2, 1}
    -- Head icon position offset (optional)
    self.head_icon_offset = {0,0}
    -- Menu icon position offset (optional)
    self.menu_icon_offset = nil

    -- Message shown on gameover (optional)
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
