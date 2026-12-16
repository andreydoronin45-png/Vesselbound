local character, super = Class(PartyMember, "vessel")

function character:init()
    super.init(self)

    self.name = (Game and Game.save_name and Game.save_name ~= "") and Game.save_name or "Vessel"

    self:setActor("vessel_dark")
    self:setLightActor("vessel_light")
    self:setDarkTransitionActor("kris_dark_transition")

    self.usedup = false
    self.savedata = {}

    self.level = Game.chapter
    self.title = "Leader\ncontrols the party"

    self.soul_priority = 9
    self.soul_color = {1, 0, 0}

    self.has_act = true
    self.has_spells = true
    self.has_xact = false
    self.xact_name = "V-Action"

    self:addSpell("save")
    self:addSpell("load")
    self:addSpell("connect")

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
        self.stats = { health = 90, attack = 6, defense = 2, magic = 0 }
    elseif Game.chapter == 2 then
        self.stats = { health = 120, attack = 7, defense = 2, magic = 0 }
    elseif Game.chapter == 3 then
        self.stats = { health = 160, attack = 8, defense = 2, magic = 0 }
    elseif Game.chapter == 4 then
        self.stats = { health = 200, attack = 10, defense = 2, magic = 0 }
    elseif Game.chapter >= 5 then
        self.stats = { health = 240, attack = 12, defense = 2, magic = 0 }
    end

    if Game.chapter == 1 then
        self.max_stats = { health = 120 }
    elseif Game.chapter == 2 then
        self.max_stats = { health = 160 }
    elseif Game.chapter == 3 then
        self.max_stats = { health = 200, attack = 16 }
    elseif Game.chapter == 4 then
        self.max_stats = { health = 240, attack = 19 }
    elseif Game.chapter >= 5 then
        self.max_stats = { health = 280, attack = 19 }
    end

    self.stronger_absent = {"kris", "susie", "ralsei"}

    self.weapon_icon = "ui/menu/equip/sword"
    self:setWeapon("red_sword")

    if Game.chapter <= 2 then
        self.lw_weapon_default = "light/pencil"
    elseif Game.chapter == 3 then
        self.lw_weapon_default = "light/mech_pencil"
    elseif Game.chapter >= 4 then
        self.lw_weapon_default = "light/cactusneedle"
    end
    self.lw_armor_default = "light/bandage"

    self.color = {1, 0, 0}
    self.dmg_color = {1, 0, 0}
    self.attack_bar_color = {1, 0, 0}
    self.attack_box_color = {1, 0, 0}
    self.xact_color = {1, 0.1, 0.1}

    self.menu_icon = "party/vessel/head"
    self.head_icons = "party/vessel/icon"
    self.name_sprite = "party/vessel/name"

    self.attack_sprite = "effects/attack/hit"
    self.attack_sound = "laz_c"
    self.attack_pitch = 0.8

    self.battle_offset = {2, 1}
    self.head_icon_offset = nil
    self.menu_icon_offset = nil
    self.gameover_message = nil
end

function character:getName()
    return (Game and Game.save_name and Game.save_name ~= "") and Game.save_name:sub(1, 6) or "Vessel"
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
        Draw.draw(icon, x - 26, y + 6, 0, 2, 2)
        love.graphics.print("Power:", x, y)
        love.graphics.print("100", x + 130, y)
        return true
    elseif index == 2 then
        return true
    elseif index == 3 then
        local icon = Assets.getTexture("ui/menu/icon/fire")
        Draw.draw(icon, x - 26, y + 6, 0, 2, 2)
        love.graphics.print("Guts:", x, y)
        return true
    end
end

function character:getGameOverMessage(main)
    local determined = main:getName() .. "![wait:10]\nStay determined..."
    return Utils.pick({
        {"You cannot give\nup just yet...", determined},
        {"You're going to\nbe alright!", determined},
        {"It cannot end\nnow!", determined},
        {"Don't lose hope!", determined},
        {"Our fate rests\nupon you...", determined}
    })
end

return character
