local Dummy, super = Class(EnemyBattler)

function Dummy:init()
    super.init(self)

    
    self.name = "Dummy"
    
    self:setActor("dummy")

    
    self.max_health = 450
    self.health = 450
    
    self.attack = 4
    
    self.defense = 0
    
    self.money = 100

    
    self.spare_points = 20

    
    self.waves = {
        "basic",
        "aiming",
        "movingarena"
    }

    
    self.dialogue = {
        "..."
    }

    
    self.check = "AT 4 DF 0\n* Cotton heart and button eye\n* Looks just like a fluffy guy."

    
    self.text = {
        "* The dummy gives you a soft\nsmile.",
        "* The power of fluffy boys is\nin the air.",
        "* Smells like cardboard.",
    }
    
    self.low_health_text = "* The dummy looks like it's\nabout to fall over."

    
    self:registerAct("Smile")
    
    
    self:registerAct("Tell Story", "", {"ralsei"})
end

function Dummy:onAct(battler, name)
    if name == "Smile" then
        
        self:addMercy(100)
        
        self.dialogue_override = "... ^^"
        
        return {
            "* You smile.[wait:5]\n* The dummy smiles back.",
            "* It seems the dummy just wanted\nto see you happy."
        }

    elseif name == "Tell Story" then
        
        for _, enemy in ipairs(Game.battle.enemies) do
            
            enemy:setTired(true)
        end
        return "* You and Ralsei told the dummy\na bedtime story.\n* The enemies became [color:blue]TIRED[color:reset]..."

    elseif name == "Standard" then 
        
        self:addMercy(50)
        if battler.chara.id == "ralsei" then
            
            return "* Ralsei bowed politely.\n* The dummy spiritually bowed\nin return."
        elseif battler.chara.id == "susie" then
            
            Game.battle:startActCutscene("dummy", "susie_punch")
            return
        else
            
            return "* "..battler.chara:getName().." straightened the\ndummy's hat."
        end
    end

    
    
    return super.onAct(self, battler, name)
end

return Dummy