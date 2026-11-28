local RedDummy, super = Class(EnemyBattler)

function RedDummy:init()
    super.init(self)

    -- Enemy name
    self.name = "Red Dummy"
    -- Sets the actor, which handles the enemy's sprites (see scripts/data/actors/dummy.lua)
    self:setActor("red_dummy")

    -- Enemy health
    self.max_health = 650
    self.health = 650
    -- Enemy attack (determines bullet damage)
    self.attack = 20
    -- Enemy defense (usually 0)
    self.defense = 0
    -- Enemy reward
    self.money = 80

    -- Mercy given when sparing this enemy before its spareable (20% for basic enemies)
    self.spare_points = 10
    local agitated = false

    -- List of possible wave ids, randomly picked each turn
    self.waves = {
        "basic",
        "aiming",
        "movingarena",
        "red_basic"
    }

    -- Dialogue randomly displayed in the enemy's speech bubble
    self.dialogue = {
        "...>:("
    }

    -- Check text (automatically has "ENEMY NAME - " at the start)
    self.check = "AT 20 DF 0\n* the dummy seems to hold a grudge."

    -- Text randomly displayed at the bottom of the screen each turn
    self.text = {
        "* The dummy seems upset.",
        "* The power of angry boys is\nin the air."
    }
    -- Text displayed at the bottom of the screen when the enemy has low health
    self.low_health_text = "* The dummy seems to persist in its anger\neven as it weakens."

    -- Register act called "Smile"
    self:registerAct("Smile")
    self:registerAct("Apologize")
    -- Register party act with Ralsei called "Tell Story"
    -- (second argument is description, usually empty)
    self:registerAct("Tell Story", "", {"ralsei"})
    self:registerAct("Teach Recipe", "", {"vessel","green"})
end

--function RedDummy:onTurnStart()
    --Game.battle.music:setPitch(0.6)
--end


function RedDummy:onAct(battler, name)
    if name == "Smile" then
        self:addMercy(-20)
        -- Change this enemy's dialogue for 1 turn
        self.dialogue_override = "... >:("
        -- Act text (since it's a list, multiple textboxes)
        return {
            "* You smile.[wait:5]\n* the dummy takes offense to your smile.",
            "* Seems the dummy is insulted by your smile."
        }

    elseif name == "Apologize" then
        -- Give the enemy 50% mercy
        self:addMercy(100)
        if agitated == true then
            for _, enemy in ipairs(Game.battle.enemies) do
                -- Make the enemy tired
                enemy.attack = enemy.attack - 5
            end
            agitated = false
        end
        -- Change this enemy's dialogue for 1 turn
        self.dialogue_override = "... >:)"
        -- Act text (since it's a list, multiple textboxes)
        return {
            "* You apologize.[wait:5]\n* the dummy seems to accept your apology."
        }


    elseif name == "Tell Story" then
        -- Loop through all enemies
        if agitated == false then
            for _, enemy in ipairs(Game.battle.enemies) do
                -- Make the enemy tired
                enemy.attack = enemy.attack + 5
            end
            agitated = true

        end
        return "* You and Ralsei told the dummy\na bedtime story.\n* The enemies became [color:red]agitated[color:reset]..."

    elseif name == "Teach Recipe" then
        -- Loop through all enemies
         for _, enemy in ipairs(Game.battle.enemies) do
             enemy:addMercy(100)
            end

        return "* Green teached Aqua and the dummy how to make Cakes. the dummy mood improved!"

    elseif name == "Standard" then --X-Action
        -- Give the enemy 50% mercy
        self:addMercy(25)
        if battler.chara.id == "ralsei" then
            -- R-Action text
            return "* Ralsei bowed politely.\n* The dummy spiritually bowed\nin return."
        elseif battler.chara.id == "susie" then
            -- S-Action: start a cutscene (see scripts/battle/cutscenes/dummy.lua)
            return "*Susie punched the dummy.\n* The dummy seems to respect that."
            
        elseif battler.chara.id == "orange" then
            -- S-Action: start a cutscene (see scripts/battle/cutscenes/dummy.lua)
            Game.battle:startActCutscene("red_dummy", "orange_taunt")
            return

        elseif battler.chara.id == "green" then
            return "* Green adjusted the dummy's scarf."
        
        elseif battler.chara.id =="seth" then
            return "* Seth adjusted the dummy's glasses."
        else
            -- Text for any other character (like Noelle)
            return "* "..battler.chara:getName().." straightened the\ndummy's hat."
        end
    end

    -- If the act is none of the above, run the base onAct function
    -- (this handles the Check act)
    return super.onAct(self, battler, name)
end

return RedDummy