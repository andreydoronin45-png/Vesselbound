local RedDummy, super = Class(EnemyBattler)

function RedDummy:init()
    super.init(self)

    
    self.name = "Red Dummy"
    
    self:setActor("red_dummy")

    
    self.max_health = 650
    self.health = 650
    
    self.attack = 20
    
    self.defense = 0
    
    self.money = 80

    
    self.spare_points = 10
    local agitated = false

    
    self.waves = {
        "basic",
        "aiming",
        "movingarena",
        "red_basic"
    }

    
    self.dialogue = {
        "...>:("
    }

    
    self.check = "AT 20 DF 0\n* the dummy seems to hold a grudge."

    
    self.text = {
        "* The dummy seems upset.",
        "* The power of angry boys is\nin the air."
    }
    
    self.low_health_text = "* The dummy seems to persist in its anger\neven as it weakens."

    
    self:registerAct("Smile")
    self:registerAct("Apologize")
    
    
    self:registerAct("Tell Story", "", {"ralsei"})
    self:registerAct("Teach Recipe", "", {"vessel","green"})
end


    



function RedDummy:onAct(battler, name)
    if name == "Smile" then
        self:addMercy(-20)
        
        self.dialogue_override = "... >:("
        
        return {
            "* You smile.[wait:5]\n* the dummy takes offense to your smile.",
            "* Seems the dummy is insulted by your smile."
        }

    elseif name == "Apologize" then
        
        self:addMercy(100)
        if agitated == true then
            for _, enemy in ipairs(Game.battle.enemies) do
                
                enemy.attack = enemy.attack - 5
            end
            agitated = false
        end
        
        self.dialogue_override = "... >:)"
        
        return {
            "* You apologize.[wait:5]\n* the dummy seems to accept your apology."
        }


    elseif name == "Tell Story" then
        
        if agitated == false then
            for _, enemy in ipairs(Game.battle.enemies) do
                
                enemy.attack = enemy.attack + 5
            end
            agitated = true

        end
        return "* You and Ralsei told the dummy\na bedtime story.\n* The enemies became [color:red]agitated[color:reset]..."

    elseif name == "Teach Recipe" then
        
         for _, enemy in ipairs(Game.battle.enemies) do
             enemy:addMercy(100)
            end

        return "* Green teached Aqua and the dummy how to make Cakes. the dummy mood improved!"

    elseif name == "Standard" then 
        
        self:addMercy(25)
        if battler.chara.id == "ralsei" then
            
            return "* Ralsei bowed politely.\n* The dummy spiritually bowed\nin return."
        elseif battler.chara.id == "susie" then
            
            return "*Susie punched the dummy.\n* The dummy seems to respect that."
            
        elseif battler.chara.id == "orange" then
            
            Game.battle:startActCutscene("red_dummy", "orange_taunt")
            return

        elseif battler.chara.id == "green" then
            return "* Green adjusted the dummy's scarf."
        
        elseif battler.chara.id =="seth" then
            return "* Seth adjusted the dummy's glasses."
        else
            
            return "* "..battler.chara:getName().." straightened the\ndummy's hat."
        end
    end

    
    
    return super.onAct(self, battler, name)
end

return RedDummy