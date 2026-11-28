local character, super = Class(PartyMember, "vessel")

---@param usedup boolean
---@param savedata table
function character:init()
    super.init(self)

    -- Display name
    self.name = "Vessel"

    -- Actor (handles overworld/battle sprites)
    self:setActor("vessel")
    self.usedup = false

    self.savedata = {}
    --self:setLightActor("Vessel_lw")
    --self:setDarkTransitionActor("kris_dark_transition")

    -- Display level (saved to the save file)
    self.level = Game.chapter
    -- Default title / class (saved to the save file)
    self.title = "Leader\ncontrols the party"

    -- Determines which character the soul comes from (higher number = higher priority)
    self.soul_priority = 9
    -- The color of this character's soul (optional, defaults to red)
    self.soul_color = {1, 0, 0}

    -- Whether the party member can act / use spells
    self.has_act = true
    self.has_spells = true

    -- Whether the party member can use their X-Action
    self.has_xact = false
    -- X-Action name (displayed in this character's spell menu)
    self.xact_name = "V-Action"
    --self:addSpell("command")
    self:addSpell("save")
    self:addSpell("load")
    self:addSpell("connect")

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
            attack = 6,
            defense = 2,
            magic = 0
        }
    elseif Game.chapter == 2 then
        self.stats = {
            health = 120,
            attack = 7,
            defense = 2,
            magic = 0
        }
    elseif Game.chapter == 3 then
        self.stats = {
            health = 160,
            attack = 8,
            defense = 2,
            magic = 0
        }
    elseif Game.chapter == 4 then
        self.stats = {
            health = 200,
            attack = 10,
            defense = 2,
            magic = 0
        }
    elseif Game.chapter >= 5 then
        self.stats = {
            health = 240,
            attack = 12,
            defense = 2,
            magic = 0
        }
    end

    -- Max stats from level-ups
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

    -- Party members which will also get stronger when this character gets stronger, even if they're not in the party
    self.stronger_absent = {"kris","susie","ralsei"}

    -- Weapon icon in equip menu
    self.weapon_icon = "ui/menu/equip/sword"

    -- Equipment (saved to the save file)
    self:setWeapon("red_sword")

    -- Default light world equipment item IDs (saves current equipment)

   -- self.lw_armor_default = "light/bandage"

    -- Character color (for action box outline and hp bar)
    self.color = {1, 0, 0}
    -- Damage color (for the number when attacking enemies) (defaults to the main color)
    self.dmg_color = {1, 0, 0}
    -- Attack bar color (for the target bar used in attack mode) (defaults to the main color)
    self.attack_bar_color = {1, 0, 0}
    -- Attack box color (for the attack area in attack mode) (defaults to darkened main color)
    self.attack_box_color = {1, 0, 0}
    -- X-Action color (for the color of X-Action menu items) (defaults to the main color)
    self.xact_color = {1, 0.1, 0.1}

    -- Head icon in the equip / power menu
    self.menu_icon = "party/vessel/head"
    -- Path to head icons used in battle
    self.head_icons = "party/vessel/icon"
    -- Name sprite
    self.name_sprite = "party/vessel/name"

    -- Effect shown above enemy after attacking it
    self.attack_sprite = "effects/attack/hit"
    -- Sound played when this character attacks
    self.attack_sound = "laz_c"
    -- Pitch of the attack sound
    self.attack_pitch = 0.8

    -- Battle position offset (optional)
    self.battle_offset = {2, 1}
    -- Head icon position offset (optional)
    self.head_icon_offset = nil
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

function character:onPowerSelect(menu)
    if MathUtils.random() < ((Game.chapter == 1) and 0.02 or 0.04) then
        menu.kris_dog = true
    else
        menu.kris_dog = false
    end
end

function character:drawPowerStat(index, x, y, menu)
    if index == 1 then
        local icon = Assets.getTexture("ui/menu/icon/soul")
        Draw.draw(icon, x-26, y+6, 0, 2, 2)
        love.graphics.print("Power:", x, y)
        love.graphics.print("100", x+130, y)
        return true
    
    elseif index == 2 then
        --
        return true
    elseif index == 3 then
        local icon = Assets.getTexture("ui/menu/icon/fire")
        Draw.draw(icon, x-26, y+6, 0, 2, 2)
        love.graphics.print("Guts:", x, y)
        return true
    end
end

return character
