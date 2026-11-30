local spell, super = Class(Spell, "furious_knuckle")


function spell:init()
    super.init(self)

    
    self.name = "F.Knuckle"
    
    self.cast_name = "FURIOUS KNUCKLE"
    self.color = {255/255, 155/255, 75/255}

    
    self.effect = "Fist\nDamage"
    
    self.description = "Unleash a barrage of punches. Requires precision for full potential"

    
    self.cost = 84

    
    self.target = "enemy"

    
    self.tags = {"damage"}
    
    


end

function spell:getCastMessage(user, target)
    return ""
end


function spell:runAttackMinigame(user, wait)
    local index = Game.battle:getPartyIndex(user.chara.id)

    
    local attack_box = AttackBox(user, 30 + 10, index, 0, 40 + (38 * (index - 1)))
    attack_box.layer = -10 + (index * 0.01)
    Game.battle.battle_ui:addChild(attack_box)
    table.insert(Game.battle.battle_ui.attack_boxes, attack_box)
    local is_multibolt = attack_box.bolts ~= nil

    Game.battle.battle_ui.attacking = true

    
    local old_attack_done = Game.battle.attack_done
    Game.battle.attack_done = true

    local points = 0
    local finished = false

    
    while not finished do
        if not attack_box.attacked then
            local bolts_left = (not is_multibolt) or (#attack_box.bolts > 0)

            if bolts_left and Input.pressed("confirm") then 
                local hit_points = attack_box:hit()
                if hit_points ~= nil then
                    points = hit_points
                end
            elseif not is_multibolt and bolts_left and attack_box:getClose() <= -2 then
                
                
                attack_box:miss()
            end

            
            if attack_box.attacked then
                points = is_multibolt and attack_box.score or points
                finished = true
            elseif (not is_multibolt) and points > 0 then 
                
                finished = true
            end
        else
            points = is_multibolt and attack_box.score or points
            finished = true
        end

        if not finished then
            wait() 
        end
    end

    
    wait(4/30)
    
    TableUtils.removeValue(Game.battle.battle_ui.attack_boxes, attack_box)
    attack_box:remove()
    Game.battle.battle_ui.attacking = false
    Game.battle.attack_done = old_attack_done

    return points
end

function spell:onCast(user, target)
    
    local old_item = user.chara:getWeapon()

    local old_count = old_item.bolt_count
    local old_speed = old_item.bolt_speed
    local old_acceleration = old_item.bolt_acceleration
    local old_variance = old_item.multibolt_variance

    
    old_item.bolt_count = 7
    old_item.bolt_speed = 8
    old_item.bolt_acceleration = 0
    old_item.multibolt_variance = {150, 75, 75, 75, 75, 150,}


    local _, yellowhat_count = user.chara:checkArmor("yellowhat")
    local magic_part = user.chara:getStat("magic") * 6
    local attack_part = user.chara:getStat("attack") * 12

    local base_damage = math.ceil((magic_part + attack_part + (1 * yellowhat_count * 0.2)) - (target.defense * 3))

    Game.battle.timer:script(function(wait)
        
        local crit_value = spell:runAttackMinigame(user, wait)


        local score = crit_value / 700 
        
        local crit = score/100 >= 150
        local damage = math.ceil(base_damage * score)

        local x, y = user:getPosition(user.width, user.height/2, Game.battle)
        local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)      

        if crit and not user.chara:checkWeapon() == "squeaky_gloves" then 
        
            
            Game.battle:battleText("* "..user.chara:getName().." casts RAGING KNUCKLE!")
            while Game.battle.state == "BATTLETEXT" do
            wait()
            end

            self.tags = {"damage", "fatal"}
            Game.battle:startCutscene("raging_scene", "raging_orange", user, target, damage)
            
        
        else
            
          Game.battle:battleText("* "..user.chara:getName().." casts "..self:getCastName().."!")
          while Game.battle.state == "BATTLETEXT" do
                wait()
                end
            
            user:slideTo(tx - target.width , ty + target.height/2 , 0.75, "in-out-sine")
            user:setAnimation("battle/attack_ready")
            wait(0.75)
            user:setAnimation("battle/spell_ult")
            
            for i = 1,6 do
                local ix,iy =  tx + math.random(-1.5*target.width, target.width), ty+ math.random(-1.5 *target.height, target.height)
                local impact_sprite = Sprite("effects/attack/punch", ix, iy)
                impact_sprite:setOrigin(0.5, 0.5)
                impact_sprite:setScale(2,2)
                impact_sprite:play()
                Game.battle:addChild(impact_sprite)
                Game.battle:addChild(DamageNumber("damage", math.ceil(damage/7), ix, iy, {255/255, 155/255, 75/255})) 

                target:setAnimation("hurt")
                target:shake()
                Assets.playSound("snd_orange_hit")
                wait(0.12)
                impact_sprite:remove()
            end
            user:setAnimation("battle/attack_slow")
            wait(0.25)
            local impact_sprite = Sprite("effects/attack/punch", tx, ty)
            impact_sprite:setOrigin(0.5, 0.5)
            impact_sprite:setScale(3,3)
            impact_sprite:play()
            Game.battle:addChild(impact_sprite)
            target:shake()
            target:setAnimation("hurt")
            Assets.playSound("snd_orange_final")
            target:hurt(math.ceil(damage), user)
            target:flash()
            target:move(0,-40, 1)
            wait(0.2)
            impact_sprite:remove()
            wait(0.2)
            user:slideTo(x,y, 0.6, "in-out-sine")
            target:move(0, 40, 0.8)
            
        end

        Game.battle:finishAction()

        
    
        old_item.bolt_count = old_count
        old_item.bolt_speed = old_speed
        old_item.bolt_acceleration = old_acceleration
        old_item.multibolt_variance = old_variance
    end)

    return false



end

return spell