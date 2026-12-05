local Ralsei, super = Class(Encounter)

function Ralsei:init()
    super.init(self)

    Game.redacted_encounter_id = self.id

    if Game.skip_redacted_intro then
        Game.skip_redacted_intro = false
        self.awesomeness = false
        self.intro = false
        self.flash = 0
        Game.battle.background_fade_alpha = 1
    else
        self.awesomeness = true
        self.intro = true
        self.flash = 1
    end
    self.gray_arena = true

    self.text = "* Well, aren't you selfish.\n* [color:#8f8f8f]TP[color:reset] Gain reduced inside [style:GONER]LONELINESS[style:reset]."

    self.reduced_tension = true
    self.banish_goal = nil

    self.bgindex = 1
    self.castle = Assets.getTexture("misc/initial1")
    self.font = Assets.getFont("legend")
    self.music = "ralseimusic"

    self.sprite_flow_tex = Assets.getTexture("backgrounds/IMAGE_DEPTH_EXTEND_MONO_SEAMLESS")
    self.text_flow_tex = Assets.getTexture("backgrounds/IMAGE_DEPTH_EXTEND_SEAMLESS")

    self.sprite_canvas = love.graphics.newCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)
    self.echo_canvas_1 = love.graphics.newCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)
    self.echo_canvas_2 = love.graphics.newCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)
    self.text_canvas = love.graphics.newCanvas(SCREEN_WIDTH, SCREEN_HEIGHT)

    self.shaketime = 60
    self.shakingtime = 10

    self.background = false
    self.startX = 120
    self.startY = 280

    local bg = Object(0, 0)
    bg.layer = BATTLE_LAYERS["bottom"] or -100
    bg.draw = function()
        self:drawBackground(Game.battle.background_fade_alpha or 1)
    end
    Game.battle:addChild(bg)

    for i, v in pairs(Game.battle.party) do
        if v.chara and (v.chara.id == "ralsei" or v.chara.name == "Ralsei") then
            v:addFX(ShaderFX(Assets.getShader("grayscale")), "ralsei_gray")

            if v.actor then
                if not v.actor.saved_animations then
                    v.actor.saved_animations = TableUtils.copy(v.actor.animations, true)
                    v.actor.saved_offsets = TableUtils.copy(v.actor.offsets, true)
                end

                for anim_key, anim_data in pairs(v.actor.animations) do
                    if type(anim_data) == "table" and type(anim_data[1]) == "string" then
                        if anim_data[1]:sub(1, 7) == "battle/" and not anim_data[1]:find("aloneoncemore") then
                            local suffix = anim_data[1]:sub(8)
                            anim_data[1] = "battle/aloneoncemore/" .. suffix
                        end
                    end
                end

                for off_key, off_val in pairs(v.actor.saved_offsets) do
                    if off_key:sub(1, 7) == "battle/" and not off_key:find("aloneoncemore") then
                        local suffix = off_key:sub(8)
                        v.actor.offsets["battle/aloneoncemore/" .. suffix] = off_val
                    end
                end

                v:resetSprite()
            end

            for _, spell in pairs(v.chara.spells) do
                if spell.ogCost and spell.cost then
                    spell.cost = spell.ogCost
                end
            end
        end
    end

    self:addEnemy("redacted", SCREEN_WIDTH - self.startX, self.startY)

    self.randomTexts = {
        "* Why do you keep on lying?",
        "* Let it just be you.",
        "* Good. Keep smiling.",
        "* Our fate is already decided.",
        "* Are you sure? You have forgotten me\nmany times before",
        "* Will you forget me too?",
        "* he SHOULD be happy...\nshouldn't he?",
        "* So tell me... Is that your\nidea of paradise?",
        "* What else are you hiding?",
        "* You can run from your demons.\nUntil you are exhausted."
    }

    local function GetUI()
        if not Game.battle.tension_bar or not Game.battle.battle_ui then
            return nil
        end
        return Game.battle.tension_bar, Game.battle.battle_ui
    end

    self.previous_border = Game:getBorder()
    Game:setBorder("exiled_kingdom")

    Game.battle.timer:afterCond(GetUI, function ()
        local tpbar, ui = GetUI()
        if tpbar and ui then
            tpbar:addFX(ShaderFX(Assets.getShader("grayscale")))
            ui:addFX(ShaderFX(Assets.getShader("grayscalered")))
        end
    end)

    Game.battle.timer:every(1/3, function ()
        self.bgindex = self.bgindex + 1
    end)
end

function Ralsei:onBattleStart()
    super.onBattleStart(self)
    self.intro = false
    if self.flash > 0 then
        Game.battle.timer:tween(0.5, self, {flash = 0})
    end
    self.default_xactions = false
    Game.battle:registerXAction("ralsei", "Confess", "Face the\ntruth", 25)
end


function Ralsei:onBattleEnd()
    Game.redacted_encounter_id = nil
    if Game.battle then
        Game.battle.redacted_mercy_locked = nil
    end

    if self.cleanup_done then return end
    self.cleanup_done = true
    for i, v in pairs(Game.battle.party) do
        if v.chara and (v.chara.id == "ralsei" or v.chara.name == "Ralsei") then
            v:removeFX("ralsei_gray")

            if v.actor and v.actor.saved_animations then
                v.actor.animations = v.actor.saved_animations
                v.actor.offsets = v.actor.saved_offsets
                v.actor.saved_animations = nil
                v.actor.saved_offsets = nil
                v:resetSprite()
            end

            for _, spell in pairs(v.chara.spells) do
                if spell.ogCost and spell.cost then
                    spell.cost = spell.ogCost
                end
            end
        end
    end
    if self.sprite_canvas then
        self.sprite_canvas:release()
        self.sprite_canvas = nil
    end
    if self.echo_canvas_1 then
        self.echo_canvas_1:release()
        self.echo_canvas_1 = nil
    end
    if self.echo_canvas_2 then
        self.echo_canvas_2:release()
        self.echo_canvas_2 = nil
    end
    if self.text_canvas then
        self.text_canvas:release()
        self.text_canvas = nil
    end
    Game:setBorder(self.previous_border or (Game.world and Game.world.map and Game.world.map.border) or "simple")
end

function Ralsei:drawBackground(fade)
    if not self.sprite_canvas or not self.echo_canvas_1 or not self.echo_canvas_2 or not self.text_canvas then
        return
    end

    if not self.frozen_bg then
        self.siner = (self.siner or 0) + DTMULT
    end

    self.shaketimer = (self.shaketimer or self.shaketime) - DTMULT
    self.shakingtimer = (self.shakingtimer or self.shakingtime)

    local prop_ysin = math.cos(self.siner / 12) * 4
    local ysin = prop_ysin * 2
    love.graphics.setColor(1, 1, 1, fade)

    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    local index = MathUtils.wrapIndex(self.bgindex, 5)
    love.graphics.setColor(1, 1, 1, fade * .8)
    love.graphics.draw(Assets.getTexture("ui/vintage/vintage_" .. index), 0, 0)

    local ox = self.castle:getWidth() / 2
    local oy = self.castle:getHeight() / 2

    local shake = 0
    if self.shaketimer <= 0 then
        shake = TableUtils.pick({1, -1})
        self.shakingtimer = self.shakingtimer - DTMULT
        if self.shakingtimer <= 0 then
            self.shaketimer = self.shaketime
            self.shakingtimer = self.shakingtime
        end
    end

    local function drawCenteredText(text, x, y, r, sx, sy)
        love.graphics.setFont(self.font)
        local lines = StringUtils.split(text, "\n")
        local line_h = self.font:getHeight()
        local total_h = line_h * #lines

        for i, line in ipairs(lines) do
            local w = self.font:getWidth(line)
            local offset_y = (i - 1) * line_h - (total_h / 2)
            local line_offset_x = (i == 1) and -3 or 0
            love.graphics.print(line, x + line_offset_x, y + offset_y * (sy or 1), r or 0, sx or 1, sy or 1, w / 2, 0)
        end
    end

    local scroll = math.ceil(self.siner / 2)

    local function renderCastleLayer(canvas, bg_shade, bg_alpha, tex_shade, tex_alpha, scroll_mult)
        Draw.pushCanvas(canvas, { stencil = true })
        love.graphics.clear(0, 0, 0, 0)
        love.graphics.stencil(function()
            local last_shader = love.graphics.getShader()
            love.graphics.setShader(Kristal.Shaders["Mask"])
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(self.castle, SCREEN_WIDTH / 2 + shake, SCREEN_HEIGHT / 2 - 105 - ysin, 0, 2, 2, ox, oy)
            love.graphics.setShader(last_shader)
        end, "replace", 1)
        love.graphics.setStencilTest("greater", 0)
        Draw.setColor(bg_shade, bg_shade, bg_shade, bg_alpha)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        Draw.setColor(tex_shade, tex_shade, tex_shade, tex_alpha)
        Draw.drawWrapped(self.sprite_flow_tex, true, true, scroll * scroll_mult, scroll * scroll_mult, 0, 2, 2)
        love.graphics.setStencilTest()
        Draw.popCanvas()
    end

    renderCastleLayer(self.sprite_canvas, 0.35, 1, 0.95, 0.95, 1)
    renderCastleLayer(self.echo_canvas_1, 0.55, 0.22, 0.95, 0.30, 1)
    renderCastleLayer(self.echo_canvas_2, 0.65, 0.12, 0.95, 0.18, 1)

    local text = "AND THUS, THE PRINCE\nWAS ALONE ONCE MORE."

    Draw.pushCanvas(self.text_canvas, { stencil = true })
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.stencil(function()
        local last_shader = love.graphics.getShader()
        love.graphics.setShader(Kristal.Shaders["Mask"])
        love.graphics.setColor(1, 1, 1, 1)
        drawCenteredText(text, SCREEN_WIDTH / 2 + shake, SCREEN_HEIGHT / 2 - 200 - ysin, 0, 2, 2)
        love.graphics.setShader(last_shader)
    end, "replace", 1)
    love.graphics.setStencilTest("greater", 0)
    Draw.setColor(0.25, 0.25, 0.25, 0.55)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    Draw.setColor(1, 1, 1, 0.45)
    Draw.drawWrapped(self.text_flow_tex, true, true, scroll, scroll, 0, 2, 2)
    love.graphics.setStencilTest()
    Draw.popCanvas()

    local prev_shader = love.graphics.getShader()
    love.graphics.setShader(Assets.getShader("grayscale"))

    local echo_offset_2 = prop_ysin * 1.6
    love.graphics.setColor(1, 1, 1, fade * 0.14)
    love.graphics.draw(self.echo_canvas_2, echo_offset_2, echo_offset_2)

    local echo_offset_1 = prop_ysin * 0.8
    love.graphics.setColor(1, 1, 1, fade * 0.24)
    love.graphics.draw(self.echo_canvas_1, echo_offset_1, echo_offset_1)

    love.graphics.setColor(1, 1, 1, fade * 0.45)
    love.graphics.draw(self.sprite_canvas, 0, 0)

    love.graphics.setColor(1, 1, 1, fade * 0.65)
    love.graphics.draw(self.text_canvas, 0, 0)
    love.graphics.setShader(prev_shader)

    love.graphics.setColor(0, 0, 0, fade * .2)
    for _, party in pairs(Game.battle.party) do
        love.graphics.ellipse("fill", party.x + 5, party.y - 5, 30, 5)
    end
    for _, enemy in pairs(Game.battle.enemies) do
        love.graphics.ellipse("fill", enemy.x + 10, enemy.y - 2, 50, 5)
    end
end

function Ralsei:onStateChange(old, new)
    if Game.battle and Game.battle.redacted_dying then
        if new == "TRANSITIONOUT" or new == "VICTORY" then
            Game.battle.redacted_dying = nil
        elseif new ~= "CUTSCENE" then
            Game.battle:setState("CUTSCENE")
            return
        end
    end

    if new == "ACTIONSELECT" then
        self.intro = false
        if self.flash > 0 then
            Game.battle.timer:tween(.5, self, {flash = 0})
        end
    end
end

function Ralsei:draw(fade)
    if self.intro then
        love.graphics.setColor(0, 0, 0)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    elseif not self.intro and self.flash > 0 then
        love.graphics.setColor(1, 1, 1, self.flash)
        love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    end
    
    if DEBUG_RENDER then
        love.graphics.setColor(0, 0, 0)
        love.graphics.setFont(self.font)
        local phase
        for _, v in pairs(Game.battle:getActiveEnemies()) do
            if v.base_name == "[ R E D A C T E D ]" or v.name == "[REDACTED]" then
                phase = (v.phase or 0)
                break
            end
        end
        if phase then
            love.graphics.print("PHASE: " .. tostring(phase), SCREEN_WIDTH / 2 - 180, SCREEN_HEIGHT / 2 - 100, 0, 2, 2)
        end
    end
end

function Ralsei:getPartyPosition(index)
    local battler = Game.battle.party[index]
    if battler and battler.chara and battler.chara.id == "ralsei" then
        return self.startX, self.startY
    end
    return -200, -200
end

function Ralsei:getEncounterText()
    if #self.randomTexts > 0 then
        return TableUtils.pick(self.randomTexts)
    else
        return self:getInitialEncounterText()
    end
end

function Ralsei:onDialogueEnd()
    local enemy = Game.battle and Game.battle:getEnemyBattler("redacted")
    if enemy and enemy.pending_violence_cutscene then
        local stage = enemy.pending_violence_cutscene
        enemy.pending_violence_cutscene = nil

        Game.battle:startCutscene(function(cutscene)
            if stage == 1 then
                cutscene:text("* W-what was that...? I didn't know I could...", "shock", "ralsei")
            elseif stage == 2 then
                cutscene:text("* Stop... please... It feels like I'm burning away a part of myself...", "pleading_closed", "ralsei")
            end
            Game.battle:setState("DEFENDINGBEGIN")
        end)
        return true
    end
    return super.onDialogueEnd(self)
end

return Ralsei
