return {
    intro = function(cutscene)
        Game.world.player.visible = false

        local function gonertext(text, x_offset, y_offset, persist, waitfor)
            local base_x = 0 + (x_offset or 0)
            local base_y = 120 + (y_offset or 0)

            local obj = DialogueText(
                "[speed:0.8][spacing:6][voice:none]" .. text,
                base_x,
                base_y,
                SCREEN_WIDTH,
                SCREEN_HEIGHT,
                { style = "none", line_offset = 12, align = "center" }
            )
            obj.layer = WORLD_LAYERS["textbox"]
            obj.can_advance = false
            obj.align = "center"
            obj.skip_speed = true

            local spawn_t = 0
            obj.alpha = 0

            Game.stage:addChild(obj)

            local function animateIn()
                cutscene:during(function()
                    if not obj.parent then return false end
                    spawn_t = spawn_t + DTMULT
                    if spawn_t < 8 then
                        obj.alpha = (spawn_t / 8)
                        obj.x = base_x + love.math.random(-5, 5)
                    else
                        obj.alpha = 1
                        obj.x = base_x
                        return false
                    end
                end)
            end

            local function animateOut()
                local fade = 0
                cutscene:during(function()
                    if not obj.parent then return false end
                    if fade < 1 then
                        fade = math.min(1, fade + DTMULT * 0.09)
                        obj:setColor(1, 1 - fade * 0.6, 1 - fade * 0.6, 1 - fade)
                        obj:setScale(1, math.max(0.02, 1 - fade))
                        obj.y = base_y + (fade * 14)
                    else
                        return false
                    end
                end)
                cutscene:wait(function() return fade >= 1 end)
                Game.stage:removeChild(obj)
                cutscene:wait(0.35)
            end

            animateIn()

            if not persist then
                cutscene:wait(function() return not obj:isTyping() end)
                cutscene:wait(0.55)
                obj:advance()
                cutscene:wait(function() return obj:isDone() end)
                animateOut()
            else
                cutscene:wait(waitfor)
                animateOut()
            end
        end

        local function gonerchoicer(headertext, x_text, y_text, x_choicer, y_choicer, choices, on_complete, on_select)
            local choicer = GonerChoice(x_choicer, y_choicer, choices, on_complete, on_select)
            choicer.layer = WORLD_LAYERS["textbox"]
            choicer:setSoulOffset(-50, 0)
            choicer:setSoulPosition(-50, 0)
            Game.stage:addChild(choicer)
            gonertext(headertext, x_text, y_text, true, function() return choicer.done end)
            return choicer.choice
        end

        local crash_names = { "GASTER" }
        local deny_names = {
            "BERDLY", "TORIEL", "ASRIEL", "ASGORE",
            "SANS", "PAPYRUS", "ALPHYS", "UNDYNE",
            "RUDY", "CATTY", "CATTI", "BRATTY",
            "GERSON", "JOCKINGTON", "QC"
        }
        local unique_names = { "SUSIE", "KRIS", "NOELLE" }

        love.window.setTitle("DEVICE_TERMINAL | SURVEY_PROGRAM.exe")
        local mod_heart = Mod.info.path .. "/heart_blur.png"
        if love.filesystem.getInfo("heart_blur.png") then
            love.window.setIcon(love.image.newImageData("heart_blur.png"))
        elseif love.filesystem.getInfo(mod_heart) then
            love.window.setIcon(love.image.newImageData(mod_heart))
        end
        Game:setBorder("terminal")

        local black_bg = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        black_bg:setColor(0, 0, 0, 1)
        black_bg:setParallax(0, 0)
        black_bg.layer = WORLD_LAYERS["top"] - 10
        Game.world:addChild(black_bg)

        local crt_time = 0
        local crt_fx = ShaderFX("crt_terminal", {
            elapsed = function() return crt_time end,
            screen_dim = { SCREEN_WIDTH, SCREEN_HEIGHT }
        })
        Game.stage:addFX(crt_fx)

        cutscene:during(function()
            if crt_fx.parent then
                crt_time = crt_time + DT
            else
                return false
            end
        end)

        cutscene:wait(1.5)

        gonertext("ESTABLISHING\n[wait:20]SOUL CONNECTION...", 0, -20, false)
        gonertext("SIGNAL DETECTED.", 0, -20, false)

        local soul = SoulAppearance(SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2)
        soul:setParallax(0, 0)
        soul.layer = WORLD_LAYERS["top"] + 100
        Game.world:addChild(soul)
        cutscene:wait(2.0)

        gonertext("CONNECTION\n[wait:20]STABILIZED.", 0, -20, false)
        gonertext("INITIALIZING\n[wait:20]VESSEL SYNTHESIS.", 0, -20, false)

        soul:hide()
        cutscene:wait(1.5)

        Game.world.music:stop()
        local background = TerminalBackground()
        background:setParallax(0, 0)
        background.layer = WORLD_LAYERS["top"]
        Game.world:addChild(background)
        cutscene:wait(2.5)
        gonertext("STEP 01:\n[wait:20]MORPHOLOGY SETUP.", 0, -20, false)

        local function makersection()
            local m1 = DeviceGonerMaker(SCREEN_WIDTH / 2, 185)
            m1:setParallax(0, 0)
            m1.layer = WORLD_LAYERS["top"] + 100
            m1.s = 0
            m1.STEP = 1
            Game.world:addChild(m1)
            gonertext("SELECT CRANIAL\nSTRUCTURE.", 0, -60, true, function() return m1.FINISH == 1 end)

            local m2 = DeviceGonerMaker(SCREEN_WIDTH / 2, 185)
            m2:setParallax(0, 0)
            m2.layer = WORLD_LAYERS["top"] + 100
            m2.s = 1
            m2.STEP = 2
            Game.world:addChild(m2)
            gonertext("SELECT TORSO\nCONFIGURATION.", 0, -60, true, function() return m2.FINISH == 1 end)

            local m3 = DeviceGonerMaker(SCREEN_WIDTH / 2, 185)
            m3:setParallax(0, 0)
            m3.layer = WORLD_LAYERS["top"] + 100
            m3.s = 2
            m3.STEP = 3
            Game.world:addChild(m3)
            gonertext("SELECT LOWER\nLIMB TYPE.", 0, -60, true, function() return m3.FINISH == 1 end)

            local final_m = DeviceGonerMaker(SCREEN_WIDTH / 2, 175)
            final_m:setParallax(0, 0)
            final_m.layer = WORLD_LAYERS["top"] + 100
            final_m.CANCEL = 1
            final_m.FINISH = -1
            final_m.s = -1
            final_m.STEP = 3
            Game.world:addChild(final_m)

            gonertext("ASSEMBLY\n[wait:20]COMPLETE.", 0, -60, false)
            local choice = gonerchoicer(
                "CONFIRM TEMPLATE?", 0, -60,
                220, 360,
                {
                    {
                        { "YES", 0, 0 },
                        { "<<" },
                        { ">>" },
                        { "NO", 160, 0 }
                    }
                }
            )

            if choice == "NO" then
                final_m.FINISH = 1
                cutscene:wait(0.8)
                return makersection()
            end

            return final_m
        end

        local maker = makersection()

        gonertext("TEMPLATE LOCKED.", 0, -20, false)
        gonertext("STEP 02:\n[wait:20]COGNITIVE CALIBRATION.", 0, -20, false)

        cutscene:during(function()
            if maker.init_x < 460 then
                maker.init_x = maker.init_x + (DTMULT * 2)
            else
                return false
            end
        end)
        cutscene:during(function()
            if maker.init_y < 180 then
                maker.init_y = maker.init_y + (DTMULT * 0.5)
            else
                return false
            end
        end)

        local favoritefood = gonerchoicer(
            "SET NUTRIENT\nPREFERENCE:", -100, -40,
            140, 190,
            {
                { { "SWEET", 0, 0 } }, { { "^^" } }, { { "vv" } },
                { { "SOFT", 0, 40 } }, { { "^^" } }, { { "vv" } },
                { { "SOUR", 0, 80 } }, { { "^^" } }, { { "vv" } },
                { { "SALTY", 0, 120 } }, { { "^^" } }, { { "vv" } },
                { { "PAIN", 0, 160 } }, { { "^^" } }, { { "vv" } },
                { { "COLD", 0, 200 } }
            }
        )
        Game:setFlag("favorite_food", favoritefood:lower())

        local favoritebloodtype = gonerchoicer(
            "SELECT HEMO-TYPE:", -100, -20,
            140, 230,
            {
                { { "A", 0, 0 } }, { { "^^" } }, { { "vv" } },
                { { "AB", 0, 40 } }, { { "^^" } }, { { "vv" } },
                { { "B", 0, 80 } }, { { "^^" } }, { { "vv" } },
                { { "C", 0, 120 } }, { { "^^" } }, { { "vv" } },
                { { "D", 0, 160 } }
            }
        )
        Game:setFlag("favorite_blood_type", favoritebloodtype:lower())

        local favoritecolor = gonerchoicer(
            "SET VISUAL\nSPECTRUM BIAS:", -100, -20,
            140, 230,
            {
                { { "RED", 0, 0 } }, { { "^^" } }, { { "vv" } },
                { { "BLUE", 0, 40 } }, { { "^^" } }, { { "vv" } },
                { { "GREEN", 0, 80 } }, { { "^^" } }, { { "vv" } },
                { { "CYAN", 0, 120 } }
            }
        )
        Game:setFlag("favorite_color", favoritecolor:lower())

        local gift = gonerchoicer(
            "ASSIGN PRIMARY\nBEHAVIORAL TRAIT:", -100, -20,
            140, 230,
            {
                { { "KINDNESS", 0, 0 } }, { { "^^" } }, { { "vv" } },
                { { "MIND", 0, 40 } }, { { "^^" } }, { { "vv" } },
                { { "AMBITION", 0, 80 } }, { { "^^" } }, { { "vv" } },
                { { "BRAVERY", 0, 120 } }, { { "^^" } }, { { "vv" } },
                { { "VOICE", 0, 160 } }
            }
        )
        Game:setFlag("gift", gift:lower())
        local feeling = gonerchoicer(
            "SET EMOTIONAL\nBASELINE:", -100, -20,
            140, 230,
            {
                { { "LOVE", 0, 0 } }, { { "^^" } }, { { "vv" } },
                { { "HOPE", 0, 40 } }, { { "^^" } }, { { "vv" } },
                { { "DISGUST", 0, 80 } }, { { "^^" } }, { { "vv" } },
                { { "FEAR", 0, 120 } }
            }
        )
        Game:setFlag("feeling", feeling:lower())

        local honesty = gonerchoicer(
            "VERIFY DATA\nINTEGRITY:", -100, -20,
            140, 230,
            {
                { { "VALID", 0, 0 } }, { { "^^" } }, { { "vv" } },
                { { "CORRUPT", 0, 40 } }
            }
        )
        Game:setFlag("honesty", honesty == "VALID")

        local saved_time = background.music:tell()
        background.music:play("synthesis_isolate", 1, 1)
        Assets.playSound("ui_move", 1.0, 0.5)

        local glitch_t = 0
        cutscene:during(function()
            glitch_t = glitch_t + DT
            Game.stage.x = love.math.random(-5, 5)
            Game.stage.y = love.math.random(-5, 5)
            if glitch_t >= 0.4 then
                Game.stage.x = 0
                Game.stage.y = 0
                return false
            end
        end)
        cutscene:wait(0.4)

        gonertext("NOTICE:\n[wait:20]EXTERNAL CLAUSE DETECTED.", 0, -20, false)

        local ack_prompt = DialogueText(
            "[speed:0.5][spacing:8][voice:none]YOU ACKNOWLEDGE\nTHE POSSIBILITY OF\nPAIN AND SEIZURE?",
            -100, 110, SCREEN_WIDTH, SCREEN_HEIGHT,
            { style = "GONER", line_offset = 12, align = "center" }
        )
        ack_prompt.layer = WORLD_LAYERS["textbox"]
        ack_prompt.can_advance = false
        ack_prompt:setColor(1, 0.25, 0.25, 1)
        Game.stage:addChild(ack_prompt)

        local ack_choicer = GonerChoice(140, 250, {
            { { "YES", 0, 0 } }, { { "^^" } }, { { "vv" } },
            { { "NO", 0, 40 } }
        })
        ack_choicer.layer = WORLD_LAYERS["textbox"]
        ack_choicer:setSoulOffset(-50, 0)
        ack_choicer:setSoulPosition(-50, 0)
        Game.stage:addChild(ack_choicer)

        cutscene:wait(function() return ack_choicer.done end)
        Game:setFlag("acknowledgement", ack_choicer.choice == "YES")
        ack_prompt:remove()

        Assets.playSound("ui_select", 0.9, 0.65)
        background.music:play("synthesis_loop", 1, 1)
        background.music:seek(saved_time)
        gonertext("CLAUSE LOGGED.\n[wait:15]RESUMING SYNTHESIS.", 0, -20, false)

        cutscene:during(function()
            if maker.init_x > SCREEN_WIDTH / 2 then
                maker.init_x = math.max(SCREEN_WIDTH / 2, maker.init_x - (DTMULT * 2))
            else
                return false
            end
        end)
        cutscene:during(function()
            if maker.init_y < 185 then
                maker.init_y = math.min(185, maker.init_y + (DTMULT * 0.5))
            else
                return false
            end
        end)
        cutscene:during(function()
            if maker.color[1] > 0 then
                maker.color[1] = math.max(0, maker.color[1] - (DTMULT * 0.05))
                maker.color[2] = math.max(0, maker.color[2] - (DTMULT * 0.05))
                maker.color[3] = math.max(0, maker.color[3] - (DTMULT * 0.05))
            else
                return false
            end
        end)

        gonertext("PARAMETERS SAVED.", 0, 0, false)
        gonertext("STEP 03:\n[wait:20]UNIT DESIGNATION.", 0, 0, false)

        local function handleGasterCrash(active_kb)
            if active_kb and active_kb.parent then
                active_kb:remove()
            end
            background.music:stop()
            Assets.playSound("snd_hurt1", 1.2, 0.55)

            local alert_bg = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
            alert_bg:setColor(0.75, 0, 0, 0.45)
            alert_bg.layer = 999990
            Game.stage:addChild(alert_bg)

            local err = DialogueText(
                "[speed:1.2][spacing:4][voice:none]FATAL EXCEPTION // CODE 666\n[wait:10]ACCESS DENIED.\n[wait:10]ABORTING SURVEY_PROGRAM.EXE...",
                0, 190, SCREEN_WIDTH, 200,
                { style = "none", align = "center", line_offset = 10 }
            )
            err:setColor(1, 0.15, 0.15, 1)
            err.layer = 999995
            Game.stage:addChild(err)

            local t = 0
            cutscene:during(function()
                t = t + DT
                Game.stage.x = love.math.random(-12, 12)
                Game.stage.y = love.math.random(-12, 12)
                if t >= 1.6 then
                    Game.stage.x = 0
                    Game.stage.y = 0
                    return false
                end
            end)

            cutscene:wait(1.6)
            Game.stage.x = 0
            Game.stage.y = 0

            alert_bg:remove()
            err:remove()
            Game.stage:removeFX(crt_fx)
            if black_bg and black_bg.parent then
                Game.world:removeChild(black_bg)
            end
            if background and background.parent then
                Game.world:removeChild(background)
            end
            if maker and maker.parent then
                Game.world:removeChild(maker)
            end

            love.window.setTitle("WINGDINGS-OS SERVER")
            local mod_icon = Mod.info.path .. "/icon.png"
            if love.filesystem.getInfo(mod_icon) then
                love.window.setIcon(love.image.newImageData(mod_icon))
            elseif love.filesystem.getInfo("icon.png") then
                love.window.setIcon(love.image.newImageData("icon.png"))
            end

            local term = Console()
            term.auto_start_cutscene = true
            Game.world:addChild(term)
            term:triggerGasterKick()

            cutscene:endCutscene()
        end

        local name
        local found = nil
        local gaster_triggered = false
        local keyboard
        keyboard = GonerKeyboard(
            12,
            "default",
            function(text)
                name = text
                for _, v in pairs(deny_names) do
                    if text == v then found = 1 end
                end
                for _, v in pairs(unique_names) do
                    if text == v then found = 2 end
                end
            end,
            function()
                if keyboard and keyboard.text then
                    for _, v in pairs(crash_names) do
                        if keyboard.text == v then
                            gaster_triggered = true
                        end
                    end
                end
            end
        )
        keyboard.limit = 6
        Game.stage:addChild(keyboard)

        gonertext("INPUT VESSEL ID:", 0, -80, true, function() return keyboard.done or gaster_triggered end)
        cutscene:wait(function() return keyboard.done or gaster_triggered end)

        if gaster_triggered then
            handleGasterCrash(keyboard)
            return
        end
        cutscene:during(function()
            if maker.color[1] < 1 then
                maker.color[1] = math.min(1, maker.color[1] + (DTMULT * 0.05))
                maker.color[2] = math.min(1, maker.color[2] + (DTMULT * 0.05))
                maker.color[3] = math.min(1, maker.color[3] + (DTMULT * 0.05))
            else
                return false
            end
        end)

        local fixedname = StringUtils.titleCase(name)
        Game:setFlag("name", fixedname)
        Game.save_name = fixedname

        gonertext("ID REGISTERED:\n'" .. name .. "'", 0, 0, false)
        if found == 1 or found == 2 then
            gonertext("NOTICE:\n[wait:20]ARCHIVAL MATCH FOUND.", 0, 0, false)
            found = 0
        end
        gonertext("SCANNING OPERATOR\n[wait:20]CREDENTIALS...", 0, 0, false)

        local function transliterate(str)
            local utf8_map = {
                ["А"]="A", ["Б"]="B", ["В"]="V", ["Г"]="G", ["Д"]="D", ["Е"]="E", ["Ё"]="YO",
                ["Ж"]="ZH", ["З"]="Z", ["И"]="I", ["Й"]="Y", ["К"]="K", ["Л"]="L", ["М"]="M",
                ["Н"]="N", ["О"]="O", ["П"]="P", ["Р"]="R", ["С"]="S", ["Т"]="T", ["У"]="U",
                ["Ф"]="F", ["Х"]="KH", ["Ц"]="TS", ["Ч"]="CH", ["Ш"]="SH", ["Щ"]="SHCH",
                ["Ъ"]="", ["Ы"]="Y", ["Ь"]="", ["Э"]="E", ["Ю"]="YU", ["Я"]="YA",
                ["а"]="A", ["б"]="B", ["в"]="V", ["г"]="G", ["д"]="D", ["е"]="E", ["ё"]="YO",
                ["ж"]="ZH", ["з"]="Z", ["и"]="I", ["й"]="Y", ["к"]="K", ["л"]="L", ["м"]="M",
                ["н"]="N", ["о"]="O", ["п"]="P", ["р"]="R", ["с"]="S", ["т"]="T", ["у"]="U",
                ["ф"]="F", ["х"]="KH", ["ц"]="TS", ["ч"]="CH", ["ш"]="SH", ["щ"]="SHCH",
                ["ъ"]="", ["ы"]="Y", ["ь"]="", ["э"]="E", ["ю"]="YU", ["я"]="YA"
            }

            local cp1251_map = {
                [192]="A", [193]="B", [194]="V", [195]="G", [196]="D", [197]="E", [168]="YO",
                [198]="ZH", [199]="Z", [200]="I", [201]="Y", [202]="K", [203]="L", [204]="M",
                [205]="N", [206]="O", [207]="P", [208]="R", [209]="S", [210]="T", [211]="U",
                [212]="F", [213]="KH", [214]="TS", [215]="CH", [216]="SH", [217]="SHCH",
                [218]="", [219]="Y", [220]="", [221]="E", [222]="YU", [223]="YA",
                [224]="A", [225]="B", [226]="V", [227]="G", [228]="D", [229]="E", [184]="YO",
                [230]="ZH", [231]="Z", [232]="I", [233]="Y", [234]="K", [235]="L", [236]="M",
                [237]="N", [238]="O", [239]="P", [240]="R", [241]="S", [242]="T", [243]="U",
                [244]="F", [245]="KH", [246]="TS", [247]="CH", [248]="SH", [249]="SHCH",
                [250]="", [251]="Y", [252]="", [253]="E", [254]="YU", [255]="YA"
            }

            local res = str:gsub("[\192-\255][\128-\191]+", function(c)
                return utf8_map[c] or ""
            end)

            res = res:gsub("[\128-\255]", function(c)
                return cp1251_map[string.byte(c)] or ""
            end)

            return res
        end

        local function detectSystemUser()
            local env_user = os.getenv("USERNAME") or os.getenv("USER") or os.getenv("LOGNAME")
            if env_user and env_user ~= "" then
                return env_user
            end

            local user_dir = love.filesystem.getUserDirectory() or ""
            user_dir = user_dir:gsub("[/\\]+$", "")
            local folder_name = user_dir:match("([^/\\]+)$")
            if folder_name and folder_name ~= "" then
                return folder_name
            end

            return ""
        end

        local raw_user = detectSystemUser()
        local translit_user = transliterate(raw_user)
        local truename = string.upper(translit_user):gsub("[^A-Z]", ""):sub(1, 12)

        if truename == "" or truename == "ROOT" then
            truename = "OPERATOR"
        end

        for _, v in pairs(crash_names) do
            if truename == v then
                handleGasterCrash(nil)
                return
            end
        end

        found = nil
        for _, v in pairs(deny_names) do
            if truename == v then found = 1 end
        end
        for _, v in pairs(unique_names) do
            if truename == v then found = 2 end
        end

        Game:setFlag("creator_name", StringUtils.titleCase(truename))

        gonertext("OPERATOR DETECTED:\n'" .. truename .. "'", 0, 0, false)

        if name == truename then
            gonertext("WARNING:\n[wait:20]DUPLICATE SIGNATURE.", 0, 0, false)
            gonertext("SYNC RATE:\n[wait:20]100.0%", 0, 0, false)
        elseif found == 1 or found == 2 then
            gonertext("OPERATOR '" .. truename .. "'\n[wait:20]LOGGED IN ARCHIVE.", 0, 0, false)
        else
            gonertext("OPERATOR '" .. truename .. "'\n[wait:20]AUTHORIZED.", 0, 0, false)
        end

        gonertext("BINDING SOUL\n[wait:20]CONNECTION...", 0, 0, false)
        gonertext("DEPLOYING UNIT\n[wait:20]TO SECTOR 01.", 0, 0, false)

        love.window.setTitle(Mod.info.name or "Deltarune")
        local mod_icon = Mod.info.path .. "/icon.png"
        if love.filesystem.getInfo(mod_icon) then
            love.window.setIcon(love.image.newImageData(mod_icon))
        elseif love.filesystem.getInfo("icon.png") then
            love.window.setIcon(love.image.newImageData("icon.png"))
        end

        Assets.playSound("dtrans_lw")
        background.music:fade(0, 2.0)

        local white_flash = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        white_flash:setColor(1, 1, 1, 0)
        white_flash.layer = 999998
        Game.stage:addChild(white_flash)

        local glitch_layer = Object(0, 0)
        glitch_layer.layer = 999999
        glitch_layer.intensity = 0
        glitch_layer.draw = function(self)
            local power = self.intensity
            if power <= 0 then return end

            local count = math.floor(4 + power * 36)
            for i = 1, count do
                local gx = love.math.random(-40, SCREEN_WIDTH)
                local gy = love.math.random(0, SCREEN_HEIGHT)
                local gw = love.math.random(50, 320)
                local gh = love.math.random(2, 20)

                local mode = love.math.random(1, 4)
                if mode == 1 then
                    love.graphics.setColor(1, 0, 0.15, 0.8 * power)
                elseif mode == 2 then
                    love.graphics.setColor(0, 1, 0.85, 0.8 * power)
                elseif mode == 3 then
                    love.graphics.setColor(0, 0, 0, 0.9 * power)
                else
                    love.graphics.setColor(1, 1, 1, 0.95 * power)
                end
                love.graphics.rectangle("fill", gx, gy, gw, gh)
            end

            if power > 0.35 and power < 0.95 then
                local squeeze = ((power - 0.35) / 0.6) * (SCREEN_HEIGHT * 0.46)
                love.graphics.setColor(0, 0, 0, 1)
                love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, squeeze)
                love.graphics.rectangle("fill", 0, SCREEN_HEIGHT - squeeze, SCREEN_WIDTH, squeeze)

                love.graphics.setColor(1, 1, 1, 0.95)
                love.graphics.rectangle("fill", 0, squeeze, SCREEN_WIDTH, 3)
                love.graphics.rectangle("fill", 0, SCREEN_HEIGHT - squeeze - 3, SCREEN_WIDTH, 3)
            end
        end
        Game.stage:addChild(glitch_layer)

        local transition_time = 0
        local duration = 2.0

        cutscene:during(function()
            transition_time = transition_time + DT
            local progress = math.min(1, transition_time / duration)

            white_flash.alpha = progress ^ 1.5
            glitch_layer.intensity = progress

            local shake = 3 + (progress * 24)
            Game.stage.x = love.math.random(-shake, shake)
            Game.stage.y = love.math.random(-shake, shake)

            if love.math.random() < (0.18 + progress * 0.45) * DTMULT then
                Assets.playSound("ui_move", 0.6 + progress * 0.4, love.math.random(40, 220) / 100)
            end

            if progress >= 1 then
                Game.stage.x = 0
                Game.stage.y = 0
                return false
            end
        end)

        cutscene:wait(duration)
        Game.stage.x = 0
        Game.stage.y = 0
        glitch_layer:remove()
        cutscene:wait(2.0)

        Game.stage:removeFX(crt_fx)
        background.music:stop()
        if black_bg and black_bg.parent then
            Game.world:removeChild(black_bg)
        end
        Game.world:removeChild(background)
        Game.world:removeChild(maker)

        Game:setPartyMembers("vessel")
        local player = Game.world.player
        player:setActor("vessel_dark")
        if player.sprite then
            player.sprite:remove()
        end
        player.sprite = player.actor:createSprite()
        player:addChild(player.sprite)
        player.sprite.alpha = 1

        cutscene:wait(0.1)
        player.visible = true
        cutscene:loadMap("Meat_room0")

        cutscene:during(function()
            if white_flash.alpha > 0 then
                white_flash.alpha = math.max(0, white_flash.alpha - (DT / 2))
            else
                white_flash:remove()
                return false
            end
        end)
        cutscene:wait(2)
    end
}
