local character, super = Class(PartyMember, "vessel")

function character:init()
    super.init(self)

    self.name = Game.save_name

    self:setActor("vessel")
    self:setLightActor("vessel")
    self:setDarkTransitionActor("kris_dark_transition")

    self.level = Game.chapter
    if Game.chapter == 1 then
        self.title = "Player.\nClient of the\nSURVEY PROGRAM."
    elseif Game.chapter == 2 then
        self.title = "Leader.\nCommands the party\nwith various ACTs."
    elseif Game.chapter == 3 then
        self.title = "Protag.\nThe shining star\nof the show."
    else
        self.title = "Dark Angel.\nCaries out fate\nby their SOUL."
    end
    

    self.soul_priority = 2
    self.soul_color = {1, 0, 0}

    self.has_act = true
    self.has_spells = false

    self.has_xact = false
    self.xact_name = "P-Action"

    if Game.chapter == 1 then
        self.health = 90
    elseif Game.chapter == 2 then
        self.health = 120
    elseif Game.chapter == 3 then
        self.health = 160
    else
        self.health = 200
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
    else
        self.stats = {
            health = 200,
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
            health = 200
        }
    else
        self.max_stats = {
            health = 240
        }
    end
    
    self.stronger_absent = {"noelle","susie","ralsei"}

    self.weapon_icon = "ui/menu/equip/sword"

    if Game.chapter <= 2 then
        self:setWeapon("wood_blade")
        if Game.chapter == 2 then
            self:setArmor(1, "amber_card")
            self:setArmor(2, "amber_card")
        end
    elseif Game.chapter == 3 then
        self:setWeapon("mechasaber")
        self:setArmor(1, "amber_card")
        self:setArmor(2, "glowwrist")
    elseif Game.chapter >= 4 then
        self:setWeapon("saber10")
        self:setArmor(1, "gingerguard")
        self:setArmor(2, "glowwrist")
    end

    if Game.chapter <= 2 then
        self.lw_weapon_default = "light/pencil"
    elseif Game.chapter == 3 then
        self.lw_weapon_default = "light/mech_pencil"
    elseif Game.chapter >= 4 then
        self.lw_weapon_default = "light/cactusneedle"
    end
    self.lw_armor_default = "light/bandage"

    self.color = {1, 0, 0}
    self.dmg_color = {1, 0.5, 0.5}
    self.attack_bar_color = {1, 0, 0}
    self.attack_box_color = {0.75, 0, 0}
    self.xact_color = {1, 0.5, 0.5}

    self.menu_icon = "party/vessel/head"
    self.head_icons = "party/vessel/icon"

    self.name_sprite = nil

    self.attack_sprite = "effects/attack/cut_v"
    self.attack_sound = "laz_c"
    self.attack_pitch = 1

    self.battle_offset = {2, 1}
    self.head_icon_offset = nil
    self.menu_icon_offset = nil

    self.gameover_message = nil
end

function character:onLevelUp(level)
    self:increaseStat("health", 2)
    if level % 10 == 0 then
        self:increaseStat("attack", 1)
    end
end

function character:getGameOverMessage(main)
    local determined = main:getName().."![wait:10]\nStay determined..."
    return Utils.pick({{"You cannot give\nup just yet...", determined}, {"You're going to\nbe alright!", determined}, {"It cannot end\nnow!", determined}, {"Don't lose hope!", determined}, {"Our fate rests\nupon you...", determined}})
end

function character:drawPowerStat(index, x, y, menu)

end

function character:getName()
    return Game and Game.save_name:sub(1,6) or "You"
end

return character
