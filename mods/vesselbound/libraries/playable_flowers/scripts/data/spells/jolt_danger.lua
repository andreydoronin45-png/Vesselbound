local spell, super = Class(Spell, "jolt_danger")



function spell:init()
    super.init(self)

    -- Display name
    self.name = "Jolt Danger"
    -- Name displayed when cast (optional)
    self.cast_name = nil

    -- Battle description
    self.effect = "Elec DMG\nDEF LOW"
    -- Menu description
    self.description = "Strike the enemy weakest point, lowering their defense. Damage depends on Magic"

    -- TP cost
    self.cost = 40

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "enemy"

    -- Tags that apply to this spell
    self.tags = {"electric", "damage", "debuff"}
end

function spell:getCastMessage(user, target)
    local _, yellowhat_count = user.chara:checkArmor("yellowhat")
    local number = math.abs(target.defense - math.ceil(3 + (user.chara:getStat("magic") / 5 ) + (yellowhat_count* 1.2)))
    return "* "..user.chara:getName().." casts "..self:getCastName().."!\n"..target.name.." DEFENSE dropped by "..number.."!"
end


function spell:onCast(user, target)

    local function createParticle(x, y)
        local sprite = Sprite("effects/seth/seth_danger", x, y)
        sprite:setOrigin(0.5, 0.5)
        sprite:setScale(1.5)
        sprite.layer = BATTLE_LAYERS["above_battlers"]
        Game.battle:addChild(sprite)
        return sprite
    end

    local x, y = target:getRelativePos(target.width/2, target.height/2, Game.battle)

    local particles = {}
    Game.battle.timer:script(function(wait)
        wait(1/30)
        Assets.playSound("snd_seth_spark")
        particles[1] = createParticle(x-25, y-20)
        wait(6/30)
        particles[2] = createParticle(x+25, y-20)
        wait(6/30)
        particles[3] = createParticle(x, y+20)
        wait(6/30)
  
        local effect = Sprite("effects/seth/slam", x, y)
        effect:setOrigin(0.5, 0.5)
        effect:setScale(2)

        effect:play(1/10, true)
        Game.battle:addChild(effect)
        Assets.playSound("snd_seth_sparkeffect")

        wait(1/30)
        for _,particle in ipairs(particles) do
            particle:remove()
        end
        wait(4/30)
        local _, yellowhat_count = user.chara:checkArmor("yellowhat")
        local damage = math.ceil((user.chara:getStat("magic") * 7) + (user.chara:getStat("attack") * 3) - (target.defense * 3))
        target:hurt(damage, user)
        target.defense = target.defense - math.ceil(3 + (user.chara:getStat("magic") / 5 ) + (yellowhat_count* 1.2))
        Game.battle:finishActionBy(user)
        wait(0.9)
        effect:remove()
    end)

    return false
end


return spell