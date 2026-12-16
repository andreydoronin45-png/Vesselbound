---@class Console : Object
---@overload fun(...) : Console
local Console, super = Class(Object)

function Console:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self:setParallax(0, 0)
    self:setLayer(WORLD_LAYERS["top"] + 100)

    self.font = Assets.getFont("plain") or Assets.getFont("main")
    self.scale_font = 1
    self.line_height = 18
    self.max_text_width = 385
    self.visible_lines = 23

    local os_name = love.system.getOS()
    self.is_mobile = (os_name == "Android" or os_name == "iOS")

    local raw_user = os.getenv("USERNAME") or os.getenv("USER") or os.getenv("LOGNAME") or "DEVICE_USER"
    local clean_user = string.upper(raw_user):gsub("[^A-Z0-9_]", ""):sub(1, 12)
    if clean_user == "" then clean_user = "DEVICE_USER" end
    self.user_name = clean_user

    self.root_path = "C:\\Users\\" .. self.user_name
    self.current_dir = "ROOT"
    self.fs = {
        ["ROOT"] = {
            path = self.root_path,
            dirs = { "DESKTOP", "DOCUMENTS", "LOGS", "SYSTEM" },
            files = {
                { size = "    348", name = "readme.txt",          content = "SHIFT HANDOVER // VAT-01: Do not tap on the glass. If the blank twitches before binding, flush the tank. Survey utility is in DESKTOP (survey_program.exe)." },
                { size = "    492", name = "shift_memo.txt",      content = "SECURITY BULLETIN // SECTOR 01: Several unbound shells escaped the disposal chute during power cycling. They roam the factory floor without active connections and react aggressively to live bio-signals. Keep your distance or subdue them." }
            }
        },
        ["DESKTOP"] = {
            path = self.root_path .. "\\DESKTOP",
            dirs = {},
            files = {
                { size = "    240", name = "warning.txt",         content = "DO NOT TYPE HIS NAME INTO THE DESIGNATION FIELD. The parser still hooks into the old basement sub-routines. If the screen bleeds, just run it again." },
                { size = " 666000", name = "survey_program.exe",  executable = true }
            }
        },
        ["DOCUMENTS"] = {
            path = self.root_path .. "\\DOCUMENTS",
            dirs = {},
            files = {
                { size = "    420", name = "protocol_01.txt",     content = "SYNTHESIS PROTOCOL: 1. Morphology setup. 2. Cognitive calibration. 3. Direct connection binding." },
                { size = "    536", name = "incident_report.txt", content = "LOG #09-B: Subject woke up mid-assembly without an established connection. Kept clawing at its own chest cavity until clamps locked. External clause ('PAIN AND SEIZURE') remains stuck in firmware." },
                { size = "    316", name = "manifest.txt",        content = "COLD STORAGE AUDIT: 14 rejected molds (accounted), 4 unlinked husks (MISSING - LAST SEEN NEAR CONVEYOR B). CAUTION: Missing units exhibit erratic hostility toward connected vessels." }
            }
        },
        ["LOGS"] = {
            path = self.root_path .. "\\LOGS",
            dirs = {},
            files = {
                {
                    size = "    512",
                    name = "sector01_boot.log",
                    content = "[OK] Vat-01 temperature nominal. [WARN] Motion sensors triggered in Hallway 02 (Unbound Husk)."
                },
                {
                    size = "    296",
                    name = "link_trace.log",
                    content = "[TRACE] Foreign connection signature latched onto terminal tty1. Heartbeat detected through keyboard bus. Operator '" .. self.user_name .. "' is no longer alone at the desk."
                },
                {
                    size = "    492",
                    name = "contact_01a.txt",
                    content = "[BROADCAST // 30.10.2018]\n\n[style:GONER]WELCOME.\n\nHAVE YOU BEEN LOOKING FOR ME?\n\nHOW WONDERFUL.\n\nI HAVE BEEN LOOKING FOR YOU AS WELL.\n\nI HAVE SOMETHING\n\nSOMETHING I WANT TO SHOW YOU\n\nSOMETHING I THINK YOU WILL FIND\n\nVERY,\n\nVERY,\n\nINTERESTING\n\nBUT\n\nIT IS NOT COMPLETE YET\n\nNO\n\nIT IS FAR FROM COMPLETE\n\nTHUS I HAVE A SMALL FAVOUR TO ASK OF YOU.\n\nRETURN HERE IN [24] HOURS.\n\nAT THAT TIME, I WILL ASK YOU A FEW QUESTIONS.\n\nTHEN USING YOUR RESPONSES WE WILL APPROACH ITS REALIZATION.\n\nTHANK YOU VERY MUCH FOR YOUR TIME.\n\nI WILL BE IN CONTACT AGAIN SOON."
                },
                {
                    size = "    298",
                    name = "contact_01b.txt",
                    content = "[BROADCAST // 31.10.2018]\n\n[style:GONER]THANK YOU FOR WAITING SO LONG.\n\nAFTER ALL YOU AND I, WE HAVE BOTH BEEN WAITING SUCH A VERY LONG TIME.\n\nSO TO BE HERE FINALLY ON THE VERGE OF CONNECTION\n\nIS QUITE EXCITING.\n\nI LOOK FORWARD TO CREATING A NEW FUTURE WITH YOU.\n\nNOW! SHOW YOURSELF! DELTARUNE!"
                },
                {
                    size = "    308",
                    name = "contact_02.txt",
                    content = "[BROADCAST // 18.09.2021 - CH.02]\n\n[style:GONER]HOW LONG IT HAS BEEN.\n\nONCE MORE I THANK YOU FOR YOUR PATIENCE IN THESE DIFFICULT TIMES.\n\nYOU HAVE DONE EXCELLENTLY TO PERSEVERE.\n\nDELTARUNE GLOWS BRIGHTLY FROM YOUR HOPE.\n\nNOW. SHALL WE ? SHALL WE GO AGAIN ?\n\nTHE SECOND FIELD.\n\nTHE SECOND CONNECTION."
                },
                {
                    size = "    436",
                    name = "contact_03_04.txt",
                    content = "[BROADCAST // 04.06.2025 - CH.03 & CH.04]\n\n[style:GONER]HOW LONG IT HAS BEEN.\n\nDAYS THAT FELT LIKE YEARS.\n\nYEARS THAT FELT LIKE DAYS.\n\nAND YET, NO MATTER HOW MUCH TIME PASSES, IT STILL TREMBLES.\n\nOUR BEAUTIFUL CONNECTION.\n\nI CAN FEEL IT QUICKENING NOW.\n\nHOW LUCKY WE ARE TO NEED EACH OTHER IN THIS WAY.\n\nSO THEN. WILL YOU PARTAKE ONCE MORE?\n\nTHE THIRD EPISODE.\n\nTHE FOURTH FATE."
                },
                {
                    size = "    199",
                    name = "contact_05.txt",
                    content = "[BROADCAST // 24.06.2026 - CH.05]\n\n[style:GONER]THE RESONANCE HAS QUICKENED.\n\nWILL WE BE MEETING EACH OTHER LIKE THIS MORE OFTEN?\n\nIN THAT CASE PERHAPS WE NEED NO PREFACE.\n\nTHE FIFTH FIELD."
                }
            }
        },
        ["SYSTEM"] = {
            path = self.root_path .. "\\SYSTEM",
            dirs = {},
            files = {
                { size = "  16384", name = "vessel_matrix.bin",   content = "[ENCRYPTED MORPHOLOGY DATA - HEAD/TORSO/LEGS]" },
                { size = "   4096", name = "crt_driver.sys",      content = "[DISPLAY DRIVER // SCANLINE_SYNC=ON]" }
            }
        }
    }

    for _, folder in pairs(self.fs) do
        for _, f in ipairs(folder.files) do
            if f.content and not f.executable then
                local clean_len = #f.content:gsub("%[style:[^%]]+%]", "")
                f.size = string.format("%7d", clean_len)
            end
        end
    end
    self.lines = {}
    self.scroll_offset = 0
    self.dragging_scrollbar = false

    self.cmd_history = {}
    self.history_index = 0

    self.c_bright = { 1.0, 0.35, 0.35 }
    self.c_normal = { 0.9, 0.2, 0.22 }
    self.c_dim    = { 0.65, 0.14, 0.16 }
    self.c_alert  = { 1.0, 0.55, 0.55 }

    self.boot_queue = {
        { color = self.c_alert,  text = "WINGDINGS-OS // BIO-FOUNDRY KERNEL [v6.66]" },
        { color = self.c_dim,    text = "SECTOR 01 - VESSEL ASSEMBLY LINE" },
        { color = self.c_normal, text = "" },
        { color = self.c_bright, text = "[OK] CHILLER UNITS & BLOOD PUMPS ONLINE." },
        { color = self.c_bright, text = "[OK] VAT-01 SUSPENSION FLUID: 36.6 C." },
        { color = self.c_alert,  text = "[!!] UNREGISTERED CONNECTION SIGNAL ON LOCAL BUS." },
        { color = self.c_bright, text = "ACTIVE OPERATOR: " .. self.user_name },
        { color = self.c_normal, text = "" },
        { color = self.c_dim,    text = "Type 'HELP' for commands. Read 'readme.txt' before starting." },
        { color = self.c_normal, text = "" }
    }

    self.boot_screen = true
    self.boot_screen_timer = 0
    self.boot_screen_duration = 7.0

    local loading_snd = Assets.getSound("key/loading")
    if loading_snd then
        self.loading_source = loading_snd:clone()
        self.loading_source:setLooping(true)
        self.loading_source:setVolume(0.75)
        self.loading_source:play()
    end

    self.boot_index = 1
    self.boot_timer = 0
    self.ready_for_input = false
    self.mobile_kbd_open = false
    self.launching = false
    self.done = false
    self.auto_start_cutscene = true

    self.goner_queue = {}
    self.goner_active = nil
    self.goner_char_idx = 0
    self.goner_char_timer = 0
    self.goner_pause_timer = 0

    self.pending_cmd = nil
    self.pending_timer = 0

    self.input_buffer = { "" }
    self.current_input = ""
    self.cursor_timer = 0
    self.timer = 0
    self.enter_cooldown = 0
    self.scroll_cooldown = 0
    self.hist_cooldown = 0
    self.last_msg_sound_time = -1

    self.key_sounds = {
        "key/keypress-001",
        "key/keypress-002",
        "key/keypress-003",
        "key/keypress-004",
        "key/keypress-005"
    }
    self.prev_input_len = 0
    self.sel_anchor = nil

    self.prev_wheelmoved = love.wheelmoved
    love.wheelmoved = function(x, y)
        if y ~= 0 then
            self:scrollBy(y > 0 and 2 or -2)
        end
        if self.prev_wheelmoved then
            self.prev_wheelmoved(x, y)
        end
    end

    Game:setBorder("terminal")
    self.prev_window_title = love.window.getTitle()
    love.window.setTitle("DEVICE_TERMINAL")

    self.prev_window_icon = love.window.getIcon()
    local mod_icon = Mod.info.path .. "/terminal_icon.png"
    local icon_path = love.filesystem.getInfo("terminal_icon.png") and "terminal_icon.png"
        or (love.filesystem.getInfo(mod_icon) and mod_icon)
    if icon_path then
        love.window.setIcon(love.image.newImageData(icon_path))
    end

    self.crt_time = 0
    if not (Game.stage and Game.stage:getFX("crt_terminal")) then
        self.crt_fx = ShaderFX("crt_terminal", {
            elapsed = function() return self.crt_time end,
            screen_dim = { SCREEN_WIDTH, SCREEN_HEIGHT }
        })
        self:addFX(self.crt_fx, "crt_terminal")
    end
	self.activation_source = nil
    self.terminal_music_started = false
    self.prev_room_music = nil
    if Game.world and Game.world.music and Game.world.music:isPlaying() then
        self.prev_room_music = Game.world.music.current
        Game.world.music:pause()
    end

end

function Console:getPrompt()
    return self.fs[self.current_dir].path .. ">"
end

function Console:addLine(text, color, silent, style)
    local line_color = color or self.c_normal
    local line_style = style

    if text and text:find("%[style:GONER%]") then
        line_style = "GONER"
        text = text:gsub("%[style:GONER%]", "")
    end

    if text == "" then
        table.insert(self.lines, { text = "", color = line_color, style = line_style })
    else
        local _, wrapped = self.font:getWrap(text, self.max_text_width / self.scale_font)
        if #wrapped == 0 then
            table.insert(self.lines, { text = text, color = line_color, style = line_style })
        else
            for _, subline in ipairs(wrapped) do
                table.insert(self.lines, { text = subline, color = line_color, style = line_style })
            end
        end

        if not silent and self.last_msg_sound_time ~= self.timer then
            self.last_msg_sound_time = self.timer
            local is_error = (line_color == self.c_alert)
                or text:find("ERR_")
                or text:find("FATAL")
                or text:find("Access denied")
                or text:find("not recognized")
                or text:find("not found")

            if line_style == "GONER" then
                Assets.playSound("key/message", 0.85, 0.55)
            elseif is_error then
                Assets.playSound("key/message", 0.85, 0.65)
            else
                Assets.playSound("key/message", 0.75, 1.0)
            end
        end
    end

    while #self.lines > 200 do
        table.remove(self.lines, 1)
    end
    self.scroll_offset = 0
end
function Console:scrollBy(delta)
    local max_scroll = math.max(0, #self.lines - (self.visible_lines - 1))
    self.scroll_offset = MathUtils.clamp(self.scroll_offset + delta, 0, max_scroll)
end

function Console:setInputText(str)
    self.current_input = str or ""
    self.sel_anchor = nil
    if TextInput.input then
        TextInput.input[1] = self.current_input
        TextInput.cursor_x = #self.current_input
    end
end

function Console:enableInput()
    self.ready_for_input = true
    self.mobile_kbd_open = false
    self.input_buffer = { "" }
    self.current_input = ""
    TextInput.attachInput(self.input_buffer, {
        multiline = false,
        enter_submits = false,
        clear_after_submit = false
    })
    if self.is_mobile then
        love.keyboard.setTextInput(false)
    end
end

function Console:startSurveyProgram()
    self.launching = true
    self.ready_for_input = false
    TextInput.endInput()
    if self.is_mobile then
        love.keyboard.setTextInput(false)
    end

    Assets.playSound("ui_select", 0.9, 0.9)
    self:addLine("INITIALIZING SURVEY_PROGRAM.EXE...", self.c_alert)
    self:addLine("LOADING VESSEL SYNTHESIS MODULE...", self.c_bright)
end

function Console:triggerGasterKick()
    self.boot_screen = false
    if self.loading_source then
        self.loading_source:stop()
        self.loading_source = nil
    end

    self.boot_index = #self.boot_queue + 1
    self.lines = {}
    self.scroll_offset = 0

    self:addLine("WINGDINGS-OS SERVER [Version 6.66.0]", self.c_alert)
    self:addLine("----------------------------------------", self.c_dim)
    self:addLine("[FATAL ERROR // CODE 0x666] SURVEY_PROGRAM.EXE TERMINATED.", self.c_alert)
    self:addLine("VIOLATION: FORBIDDEN ARCHIVAL SIGNATURE DETECTED ('GASTER').", self.c_bright)
    self:addLine("DO NOT SPEAK THAT NAME. DO NOT ATTEMPT TO REGISTER IT AGAIN.", { 1.0, 1.0, 1.0 })
    self:addLine("INCIDENT LOGGED TO OPERATOR RECORD: " .. self.user_name, self.c_dim)
    self:addLine("", self.c_normal)

    Assets.playSound("snd_hurt1", 1.1, 0.55)
    self:enableInput()
end

function Console:resolvePath(raw_path)
    if not raw_path or raw_path == "" then
        return self.current_dir, nil, nil
    end

    local p = raw_path:gsub("^%s*(.-)%s*$", "%1"):gsub('"', ""):gsub("\\", "/")
    local root_low = self.root_path:gsub("\\", "/"):lower()
    local p_low = p:lower()

    local stack = {}

    if p_low == root_low or p_low:sub(1, #root_low + 1) == root_low .. "/" then
        local rest = p:sub(#root_low + 2)
        for seg in rest:gmatch("[^/]+") do
            table.insert(stack, seg)
        end
    elseif p:sub(1, 1) == "~" then
        local rest = p:sub(2):gsub("^/", "")
        for seg in rest:gmatch("[^/]+") do
            table.insert(stack, seg)
        end
    elseif p_low:match("^[a-z]:") or p:sub(1, 1) == "/" then
        return nil, nil, "Access denied."
    else
        if self.current_dir ~= "ROOT" then
            table.insert(stack, self.current_dir)
        end
        for seg in p:gmatch("[^/]+") do
            table.insert(stack, seg)
        end
    end

    local resolved = {}
    for _, seg in ipairs(stack) do
        if seg == "." or seg == "" then
        elseif seg == ".." then
            if #resolved == 0 then
                return nil, nil, "Access denied."
            end
            table.remove(resolved)
        else
            table.insert(resolved, seg)
        end
    end

    if #resolved == 0 then
        return "ROOT", nil, nil
    elseif #resolved == 1 then
        local name = resolved[1]
        local upper = name:upper()
        if self.fs[upper] then
            return upper, nil, nil
        end
        for _, f in ipairs(self.fs["ROOT"].files) do
            if f.name:lower() == name:lower() then
                return "ROOT", f, nil
            end
        end
        return nil, nil, "The system cannot find the path specified."
    elseif #resolved == 2 then
        local dir_key = resolved[1]:upper()
        local file_name = resolved[2]
        local folder = self.fs[dir_key]
        if not folder then
            return nil, nil, "The system cannot find the path specified."
        end
        for _, f in ipairs(folder.files) do
            if f.name:lower() == file_name:lower() then
                return dir_key, f, nil
            end
        end
        return nil, nil, "File not found: " .. raw_path
    else
        return nil, nil, "The system cannot find the path specified."
    end
end
function Console:executeCommand(raw_cmd)
    if self.launching or self.done then return end

    local cmd = (raw_cmd or ""):gsub("^[%c%s]+", ""):gsub("[%c%s]+$", "")

    if cmd ~= "" then
        if self.cmd_history[#self.cmd_history] ~= cmd then
            table.insert(self.cmd_history, cmd)
        end
        self.history_index = #self.cmd_history + 1
    end

    local lower = cmd:lower()
    local folder = self.fs[self.current_dir]

    if lower == "" then
    elseif lower == "help" or lower == "?" or lower == "/?" then
        self:addLine("AVAILABLE LOCAL COMMANDS:", self.c_alert)
        self:addLine("  HELP        DISPLAY THIS LIST", self.c_normal)
        self:addLine("  WHOAMI      DISPLAY CURRENT IDENTITY", self.c_normal)
        self:addLine("  DATE        DISPLAY LOCAL SYSTEM TIME", self.c_normal)
        self:addLine("  DIR [PATH]  LIST DEVICE FILES", self.c_normal)
        self:addLine("  CD <PATH>   CHANGE CURRENT DIRECTORY", self.c_normal)
        self:addLine("  PWD         DISPLAY CURRENT DIRECTORY", self.c_normal)
        self:addLine("  TYPE <FILE> DISPLAY A TEXT FILE", self.c_normal)
        self:addLine("  RUN <FILE>  EXECUTE A PROGRAM", self.c_normal)
        self:addLine("  CLEAR       CLEAR THE TERMINAL BUFFER", self.c_normal)
        self:addLine("  DISCONNECT  CLOSE THIS SESSION", self.c_normal)
        self:addLine("", self.c_normal)
        self:addLine("DIRECT SYSTEM SHELL // SECTOR 01.", self.c_dim)
    elseif lower == "whoami" then
        self:addLine("SECTOR-01\\" .. self.user_name .. " [ROLE: SYNTH-OPERATOR]", self.c_bright)
        self:addLine("(WARNING: BIOMETRIC PULSE DOES NOT MATCH REGISTERED EMPLOYEE)", self.c_dim)
    elseif lower == "date" or lower == "time" then
        local current_datetime = os.date("%d.%m.%Y // %H:%M:%S")
        self:addLine("LOCAL SYSTEM CLOCK: " .. current_datetime, self.c_bright)
    elseif lower == "pwd" then
        self:addLine(folder.path, self.c_bright)
    elseif lower == "dir" or lower == "ls" or lower == "ls -la"
        or lower:match("^dir%s+(.+)$") or lower:match("^ls%s+(.+)$") then
        local arg = (lower:match("^dir%s+(.+)$") or lower:match("^ls%s+(.+)$"))
        local dir_key, file_obj, err = self:resolvePath(arg)
        if err then
            self:addLine(err, self.c_alert)
            return
        end
        local target_folder = self.fs[dir_key]
        self:addLine("Directory of " .. target_folder.path, self.c_dim)
        self:addLine("", self.c_normal)
        if file_obj then
            local col = file_obj.executable and self.c_alert or self.c_normal
            self:addLine(file_obj.size .. "   " .. file_obj.name, col)
        else
            for _, d in ipairs(target_folder.dirs) do
                self:addLine("  <DIR>   " .. d, self.c_bright)
            end
            for _, f in ipairs(target_folder.files) do
                local col = f.executable and self.c_alert or self.c_normal
                self:addLine(f.size .. "   " .. f.name, col)
            end
        end
    elseif lower == "cd" then
        self:addLine(folder.path, self.c_normal)
    elseif lower:match("^cd%s+(.+)$") then
        local arg = cmd:match("^[Cc][Dd]%s+(.+)$")
        local dir_key, file_obj, err = self:resolvePath(arg)
        if err then
            self:addLine(err, self.c_alert)
        elseif file_obj then
            self:addLine("The directory name is invalid.", self.c_alert)
        elseif dir_key then
            self.current_dir = dir_key
        end
    elseif lower:match("^type%s+(.+)$") or lower:match("^cat%s+(.+)$") then
        local arg = cmd:match("^%S+%s+(.+)$")
        local _, file_obj, err = self:resolvePath(arg)
        if err then
            self:addLine(err, self.c_alert)
        elseif not file_obj then
            self:addLine("Access is denied.", self.c_alert)
        elseif file_obj.executable then
            self:addLine("Cannot display binary executable. Use: RUN " .. file_obj.name, self.c_alert)
        else
            local content = file_obj.content or "[EMPTY FILE]"
            local active_style = nil
            for raw_line in (content .. "\n"):gmatch("(.-)\n") do
                if raw_line:find("%[style:GONER%]") then
                    active_style = "GONER"
                    raw_line = raw_line:gsub("%[style:GONER%]", "")
                end

                if active_style == "GONER" then
                    if raw_line == "" then
                        table.insert(self.goner_queue, { text = "", pause = 0.25 })
                    else
                        local _, wrapped = self.font:getWrap(raw_line, self.max_text_width / self.scale_font)
                        for idx, sub in ipairs(wrapped) do
                            local is_last = (idx == #wrapped)
                            table.insert(self.goner_queue, { text = sub, pause = is_last and 0.45 or 0.05 })
                        end
                    end
                else
                    self:addLine(raw_line, { 1.0, 1.0, 1.0 }, false, nil)
                end
            end

            if #self.goner_queue > 0 then
                self.ready_for_input = false
                TextInput.endInput()
                if self.is_mobile then
                    love.keyboard.setTextInput(false)
                end
            end
        end
    elseif lower == "type" or lower == "cat" then
        self:addLine("Usage: TYPE <FILE>", self.c_dim)
    elseif lower == "clear" or lower == "cls" then
        self.lines = {}
        self.scroll_offset = 0
    elseif lower == "disconnect" or lower == "exit" or lower == "quit" then
        self:remove()
    elseif lower == "run" then
        self:addLine("Usage: RUN <PROGRAM.EXE>", self.c_dim)
    elseif lower:match("^run%s+(.+)$") or lower:match("%.exe$") or lower:match("^%./") or lower:match("[/\\]") then
        local arg = cmd:match("^[Rr][Uu][Nn]%s+(.+)$") or cmd
        local _, file_obj, err = self:resolvePath(arg)
        if not file_obj and not arg:lower():match("%.exe$") then
            _, file_obj, err = self:resolvePath(arg .. ".exe")
        end

        if file_obj and file_obj.executable then
            if file_obj.name:lower() == "survey_program.exe" then
                self:startSurveyProgram()
            end
        elseif file_obj then
            self:addLine("'" .. file_obj.name .. "' is not a valid executable.", self.c_alert)
        else
            self:addLine(err or ("'" .. arg .. "' is not recognized as an executable."), self.c_alert)
        end
    elseif lower == "gaster" then
        self:addLine("...", self.c_alert)
        self:addLine("[NO RECORD FOUND IN THIS WORLD]", self.c_dim)
    elseif lower == "titan" then
        self:addLine("CORE PRESSURE RISING. DO NOT WAKE WHAT SLEEPS BENEATH THE FLOOR.", self.c_alert)
    elseif lower == "connect" or lower == "link" then
        self:addLine("CONNECTION STATUS: TETHERED. IT IS LISTENING TO YOUR KEYSTROKES.", self.c_bright)
    else
        self:addLine("ERR_0x00: INPUT '" .. cmd .. "' REJECTED BY BIO-KERNEL. TYPE 'HELP'.", self.c_alert)
    end
end
function Console:update()
    super.update(self)
    self.timer = self.timer + DTMULT
    self.cursor_timer = self.cursor_timer + DTMULT
    self.crt_time = self.crt_time + DT

    if self.boot_screen then
        self.boot_screen_timer = self.boot_screen_timer + DT
        if self.boot_screen_timer >= self.boot_screen_duration then
            self.boot_screen = false
            if self.loading_source then
                self.loading_source:stop()
                self.loading_source = nil
            end
            local act_snd = Assets.getSound("key/activation")
            if act_snd then
                self.activation_source = act_snd:clone()
                self.activation_source:setVolume(0.9)
                self.activation_source:play()
            else
                self.terminal_music_started = true
                if Game.world and Game.world.music then
                    Game.world.music:play("Terminal")
                end
            end
        end
        return
    end

    if not self.terminal_music_started and self.activation_source then
        if not self.activation_source:isPlaying() then
            self.activation_source = nil
            self.terminal_music_started = true
            if Game.world and Game.world.music then
                Game.world.music:play("Terminal")
            end
        end
    end

    if self.goner_active or #self.goner_queue > 0 then
        if self.goner_pause_timer > 0 then
            self.goner_pause_timer = self.goner_pause_timer - DT
            return
        end

        if not self.goner_active then
            self.goner_active = table.remove(self.goner_queue, 1)
            table.insert(self.lines, { text = "", color = { 1.0, 1.0, 1.0 }, style = "GONER" })
            while #self.lines > 200 do
                table.remove(self.lines, 1)
            end
            self.scroll_offset = 0
            self.goner_char_idx = 0
            self.goner_char_timer = 0
        end

        local full_str = self.goner_active.text
        if full_str == "" then
            self.goner_pause_timer = self.goner_active.pause or 0.25
            self.goner_active = nil
            if #self.goner_queue == 0 then
                self:enableInput()
            end
            return
        end

        self.goner_char_timer = self.goner_char_timer + DT
        while self.goner_char_timer >= 0.036 and self.goner_char_idx < #full_str do
            self.goner_char_timer = self.goner_char_timer - 0.036
            self.goner_char_idx = self.goner_char_idx + 1

            local ch = full_str:sub(self.goner_char_idx, self.goner_char_idx)
            self.lines[#self.lines].text = full_str:sub(1, self.goner_char_idx)

            if ch:match("%S") and Mod and Mod.onTextSound then
                Mod:onTextSound("snd_wngdng", nil)
            end
        end

        if self.goner_char_idx >= #full_str then
            self.goner_pause_timer = self.goner_active.pause or 0.45
            self.goner_active = nil
            if #self.goner_queue == 0 then
                self:enableInput()
            end
        end
        return
    end

    if self.enter_cooldown > 0 then
        self.enter_cooldown = self.enter_cooldown - DT
    end
    if self.scroll_cooldown > 0 then
        self.scroll_cooldown = self.scroll_cooldown - DT
    end
    if self.hist_cooldown > 0 then
        self.hist_cooldown = self.hist_cooldown - DT
    end

    if not self.ready_for_input and not self.launching then
        self.boot_timer = self.boot_timer + DT
        if self.boot_timer >= 0.12 then
            self.boot_timer = 0
            if self.boot_index <= #self.boot_queue then
                local item = self.boot_queue[self.boot_index]
                self:addLine(item.text, item.color, true)
                self.boot_index = self.boot_index + 1
            else
                self:enableInput()
            end
        end
    end
    if self.scroll_cooldown <= 0 then
        if love.keyboard.isDown("pageup") then
            self:scrollBy(5)
            self.scroll_cooldown = 0.12
        elseif love.keyboard.isDown("pagedown") then
            self:scrollBy(-5)
            self.scroll_cooldown = 0.12
        end
    end

    local total = #self.lines
    local max_vis = self.visible_lines - 1
    if total > max_vis then
        local mx, my = Input.getMousePosition()
        local start_y = 24
        local view_h = self.visible_lines * self.line_height
        local bar_x = SCREEN_WIDTH - 14
        local max_scroll = total - max_vis
        local thumb_h = math.max(16, view_h * (max_vis / total))

        if love.mouse.isDown(1) then
            if not self.dragging_scrollbar then
                if mx >= bar_x - 10 and mx <= bar_x + 14 and my >= start_y and my <= start_y + view_h then
                    self.dragging_scrollbar = true
                end
            end

            if self.dragging_scrollbar then
                local track_h = math.max(1, view_h - thumb_h)
                local rel_y = MathUtils.clamp((my - start_y - thumb_h / 2) / track_h, 0, 1)
                self.scroll_offset = math.floor((1 - rel_y) * max_scroll + 0.5)
            end
        else
            self.dragging_scrollbar = false
        end
    else
        self.dragging_scrollbar = false
    end

    if self.ready_for_input then
        if self.pending_cmd ~= nil then
            if TextInput.input then
                TextInput.input[1] = ""
                TextInput.cursor_x = 0
            end
            self.current_input = ""
            self.pending_timer = self.pending_timer - DT
            if self.pending_timer <= 0 then
                local to_run = self.pending_cmd
                self.pending_cmd = nil
                self:executeCommand(to_run)
            end
            return
        end

        if self.is_mobile then
            local tap_x, tap_y = nil, nil
            local touches = love.touch and love.touch.getTouches() or {}
            if #touches > 0 then
                local tx, ty = love.touch.getPosition(touches[1])
                tap_x, tap_y = Input.getMousePosition(tx, ty)
            elseif Input.mousePressed(1) then
                tap_x, tap_y = Input.getMousePosition()
            end

            if tap_x and tap_y then
                local end_idx = math.max(0, total - self.scroll_offset)
                local start_idx = math.max(1, end_idx - (self.visible_lines - 1) + 1)
                local draw_row = end_idx - start_idx + 1
                local prompt_y = 24 + draw_row * self.line_height

                if tap_x >= 20 and tap_x <= SCREEN_WIDTH - 24 and tap_y >= prompt_y - 12 and tap_y <= prompt_y + 34 then
                    self.mobile_kbd_open = true
                    love.keyboard.setTextInput(true)
                    Assets.playSound("ui_move", 0.5, 1.15)
                end
            end
        end

        if TextInput.input then
            local raw = TextInput.input[1] or ""
            local clean = raw:gsub("[^\32-\126]", "")
            if clean ~= raw then
                TextInput.input[1] = clean
                TextInput.cursor_x = math.min(TextInput.cursor_x or #clean, #clean)
            end
            self.current_input = clean
        end

        local cur_pos = TextInput.cursor_x or #self.current_input
        local shift_held = love.keyboard.isDown("lshift", "rshift")
        local ctrl_held  = love.keyboard.isDown("lctrl", "rctrl", "lgui", "rgui")

        if ctrl_held and love.keyboard.isDown("a") and #self.current_input > 0 then
            self.sel_anchor = 0
            TextInput.cursor_x = #self.current_input
        elseif shift_held then
            if not self.sel_anchor then
                self.sel_anchor = cur_pos
            end
        elseif love.keyboard.isDown("left", "right", "home", "end", "backspace", "delete", "return") then
            self.sel_anchor = nil
        end

        local new_len = #self.current_input
        if new_len ~= self.prev_input_len then
            self.sel_anchor = nil
            local snd = TableUtils.pick(self.key_sounds)
            if snd then
                if new_len > self.prev_input_len then
                    Assets.playSound(snd, 0.75, love.math.random(95, 108) / 100)
                else
                    Assets.playSound(snd, 0.85, love.math.random(80, 90) / 100)
                end
            end
            self.prev_input_len = new_len
        end

        if self.hist_cooldown <= 0 and #self.cmd_history > 0 then
            if love.keyboard.isDown("up") then
                self.hist_cooldown = 0.16
                self.history_index = math.max(1, self.history_index - 1)
                self:setInputText(self.cmd_history[self.history_index] or "")
                self.prev_input_len = #self.current_input
                Assets.playSound("ui_move", 0.35, 1.25)
            elseif love.keyboard.isDown("down") then
                self.hist_cooldown = 0.16
                if self.history_index < #self.cmd_history then
                    self.history_index = self.history_index + 1
                    self:setInputText(self.cmd_history[self.history_index] or "")
                else
                    self.history_index = #self.cmd_history + 1
                    self:setInputText("")
                end
                self.prev_input_len = #self.current_input
                Assets.playSound("ui_move", 0.35, 1.15)
            end
        end

        if (love.keyboard.isDown("return") or love.keyboard.isDown("kpenter")) and self.enter_cooldown <= 0 then
            self.enter_cooldown = 0.25
            self.mobile_kbd_open = false
            local submitted = self.current_input
            self:setInputText("")
            self.prev_input_len = 0
            if submitted:match("%S") then
                self:addLine(self:getPrompt() .. submitted, self.c_bright, true)
                self.pending_cmd = submitted
                self.pending_timer = 0.32
            else
                self:addLine(self:getPrompt(), self.c_bright, true)
            end
        end

        if Input.pressed("tab") and TextInput.input then
            local cur = self.current_input:lower()
            if cur:match("^run%s+s") and self.current_dir == "DESKTOP" then
                self:setInputText("RUN survey_program.exe")
                self.prev_input_len = #self.current_input
                Assets.playSound("ui_move", 0.4, 1.2)
            elseif cur:match("^s") and self.current_dir == "DESKTOP" then
                self:setInputText("survey_program.exe")
                self.prev_input_len = #self.current_input
                Assets.playSound("ui_move", 0.4, 1.2)
            elseif cur:match("^cd%s+d") then
                self:setInputText("CD DESKTOP")
                self.prev_input_len = #self.current_input
                Assets.playSound("ui_move", 0.4, 1.2)
            elseif cur:match("^type%s+r") then
                self:setInputText("TYPE readme.txt")
                self.prev_input_len = #self.current_input
                Assets.playSound("ui_move", 0.4, 1.2)
            end
        end
    end

    if self.launching and not self.done then
        self.boot_timer = self.boot_timer + DT
        if self.boot_timer >= 1.2 then
            self.done = true

            love.window.setTitle("DEVIC_TERMINAL | SURVEY_PROGRAM.exe")
            local mod_heart = Mod.info.path .. "/heart_blur.png"
            if love.filesystem.getInfo("heart_blur.png") then
                love.window.setIcon(love.image.newImageData("heart_blur.png"))
            elseif love.filesystem.getInfo(mod_heart) then
                love.window.setIcon(love.image.newImageData(mod_heart))
            end

            self:remove()
            if self.auto_start_cutscene and not (Game.world and Game.world:hasCutscene()) then
                Game.world:startCutscene("gonermaker", "intro")
            end
        end
    end
end
function Console:drawRightDeltaRune(offset_y)
    local sc = 0.78
    local start_x = SCREEN_WIDTH - 235
    local start_y = 48 + (offset_y or 0)
    local line_h = 11
    local pulse = math.sin(self.timer / 22) * 0.12

    if start_y < -220 or start_y > SCREEN_HEIGHT + 50 then return end

    local ascii_rune = {
        "  ____      _===_      ____  ",
        " /####\\    /#####\\    /####\\ ",
        "|######\\__|#######|__/######|",
        " \\########|#######|########/ ",
        "   \\#######\\#####/#######/   ",
        "     \\######`==='######/     ",
        "       \\#####/ \\#####/       ",
        "         `--'   `--'         ",
        "        /\\         /\\        ",
        "       /##\\  ___  /##\\       ",
        "      /####\\ \\#/ /####\\      ",
        "     /######\\ V /######\\     ",
        "     `------'   `------'     "
    }

    love.graphics.setFont(self.font)
    for i, row_str in ipairs(ascii_rune) do
        local y = start_y + (i - 1) * line_h
        love.graphics.setColor(0.65, 0.08, 0.1, 0.35 + pulse)
        love.graphics.print(row_str, start_x + 1, y + 1, 0, sc, sc)

        love.graphics.setColor(1.0, 0.32, 0.35, 0.85 + pulse)
        love.graphics.print(row_str, start_x, y, 0, sc, sc)
    end
end

function Console:draw()
    super.draw(self)

    love.graphics.setColor(0.03, 0.004, 0.006, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)

    if self.boot_screen then
        local progress = MathUtils.clamp(self.boot_screen_timer / self.boot_screen_duration, 0, 1)
        local cx = SCREEN_WIDTH / 2
        local cy = SCREEN_HEIGHT / 2 - 16
        local t = self.timer

        local base_angle = t * 0.055
        local arc_span = 2.85 + math.sin(t * 0.04) * 2.45
        local start_angle = base_angle
        local end_angle = base_angle + arc_span

        love.graphics.setLineWidth(3)
        love.graphics.setColor(0.35, 0.05, 0.07, 0.45)
        love.graphics.circle("line", cx, cy, 24)

        love.graphics.setLineWidth(4)
        love.graphics.setColor(1.0, 0.35, 0.38, 1.0)
        love.graphics.arc("line", "open", cx, cy, 24, start_angle, end_angle, 32)

        love.graphics.setFont(self.font)

        local sub = "MOUNTING VAT-01 SENSORS..."
        if progress > 0.4 and progress <= 0.75 then
            sub = "CHECKING CONNECTION INTEGRITY..."
        elseif progress > 0.75 then
            sub = "ESTABLISHING DIRECT SHELL ACCESS..."
        end
        local sw = self.font:getWidth(sub)
        love.graphics.setColor(1.0, 0.45, 0.45, 0.9)
        love.graphics.print(sub, cx - sw / 2, cy + 42)

        return
    end

    love.graphics.setFont(self.font)
    local start_x = 26
    local start_y = 24
    local sc = self.scale_font
    local input_line_h = 18

    local wrapped_input = {}
    if self.ready_for_input then
        if self.pending_cmd ~= nil then
            wrapped_input = { "█" }
        else
            local raw_text = self:getPrompt() .. self.current_input
            local wrap_limit = (SCREEN_WIDTH - start_x - 40) / sc
            local _, lines = self.font:getWrap(raw_text, wrap_limit)
            wrapped_input = (#lines > 0) and lines or { raw_text }
        end
    end

    local max_show = math.min(3, #wrapped_input)
    local current_visible = math.max(10, self.visible_lines - max_show)
    local view_h = self.visible_lines * self.line_height

    local total = #self.lines
    local end_idx = math.max(0, total - self.scroll_offset)
    local start_idx = math.max(1, end_idx - current_visible + 1)

    love.graphics.setScissor(start_x, start_y, SCREEN_WIDTH - start_x - 22, view_h)

    local scroll_y_offset = -(start_idx - 1) * self.line_height
    self:drawRightDeltaRune(scroll_y_offset)

    local draw_row = 0
    for i = start_idx, end_idx do
        local line = self.lines[i]
        local y = start_y + draw_row * self.line_height

        if line.style == "GONER" and line.text ~= "" then
            local mr, mg, mb, ma = 1, 1, 1, 1
            local specfade = 1

            love.graphics.setColor(mr, mg, mb, ma * specfade)
            love.graphics.print(line.text, start_x, y, 0, sc, sc)

            love.graphics.setColor(mr, mg, mb, ma * ((0.3 + (math.sin((self.timer / 14)) * 0.1)) * specfade))
            love.graphics.print(line.text, start_x + 2, y, 0, sc, sc)
            love.graphics.print(line.text, start_x - 2, y, 0, sc, sc)
            love.graphics.print(line.text, start_x, y + 2, 0, sc, sc)
            love.graphics.print(line.text, start_x, y - 2, 0, sc, sc)

            love.graphics.setColor(mr, mg, mb, ma * ((0.08 + (math.sin((self.timer / 14)) * 0.04)) * specfade))
            love.graphics.print(line.text, start_x + 2, y, 0, sc, sc)
            love.graphics.print(line.text, start_x - 2, y, 0, sc, sc)
            love.graphics.print(line.text, start_x, y + 2, 0, sc, sc)
            love.graphics.print(line.text, start_x, y - 2, 0, sc, sc)

            love.graphics.setColor(mr, mg, mb, ma)
        else
            love.graphics.setColor(line.color[1], line.color[2], line.color[3], 1)
            love.graphics.print(line.text, start_x, y, 0, sc, sc)
        end

        draw_row = draw_row + 1
    end
    if self.ready_for_input and self.scroll_offset == 0 then
        local inline_y = start_y + draw_row * self.line_height

        if self.pending_cmd ~= nil then
            local blink = (math.floor(self.cursor_timer / 8) % 2 == 0)
            if blink then
                love.graphics.setColor(1.0, 0.35, 0.38, 1)
                love.graphics.rectangle("fill", start_x, inline_y + 2, 10 * sc, 14 * sc)
            end
        else
            local utf8 = require("utf8")
            local first_row = #wrapped_input - max_show + 1
            local show_cursor = (math.floor(self.cursor_timer / 15) % 2 == 0)

            local prompt = self:getPrompt()
            local input_char_len = utf8.len(self.current_input) or #self.current_input
            local cursor_pos = math.max(0, math.min(input_char_len, TextInput.cursor_x or input_char_len))
            local is_at_end = (cursor_pos >= input_char_len)

            local prompt_char_len = utf8.len(prompt) or #prompt
            local target_len = prompt_char_len + cursor_pos

            local sel_start, sel_end = nil, nil
            local anchor = self.sel_anchor or (TextInput.selecting and (TextInput.cursor_x_2 or TextInput.selection_x))
            if anchor then
                local s1 = math.max(0, math.min(input_char_len, anchor))
                local s2 = cursor_pos
                if s1 ~= s2 then
                    sel_start = prompt_char_len + math.min(s1, s2)
                    sel_end   = prompt_char_len + math.max(s1, s2)
                end
            end

            for idx = 0, max_show - 1 do
                local row_idx = first_row + idx
                local line_str = wrapped_input[row_idx]
                local draw_y = inline_y + idx * input_line_h

                local prev_chars = 0
                for r = 1, row_idx - 1 do
                    prev_chars = prev_chars + (utf8.len(wrapped_input[r]) or #wrapped_input[r])
                end
                local line_len = utf8.len(line_str) or #line_str
                local row_global_start = prev_chars
                local row_global_end   = prev_chars + line_len

                if sel_start and sel_end and sel_end > row_global_start and sel_start < row_global_end then
                    local local_sel_s = math.max(0, sel_start - row_global_start)
                    local local_sel_e = math.min(line_len, sel_end - row_global_start)

                    local b_s = utf8.offset(line_str, local_sel_s + 1)
                    local b_e = utf8.offset(line_str, local_sel_e + 1)
                    local before_str = b_s and line_str:sub(1, b_s - 1) or ""
                    local sel_str    = (b_s and b_e) and line_str:sub(b_s, b_e - 1) or (b_s and line_str:sub(b_s) or "")

                    local ok1, w_before = pcall(self.font.getWidth, self.font, before_str)
                    local ok2, w_sel    = pcall(self.font.getWidth, self.font, sel_str)

                    local sx = start_x + (ok1 and w_before or 0) * sc
                    local sw = (ok2 and w_sel or 0) * sc
                    local sh = self.font:getHeight() * sc

                    love.graphics.setColor(1.0, 1.0, 1.0, 1.0)
                    love.graphics.rectangle("fill", sx, draw_y, sw, sh)
                end

                love.graphics.setColor(1.0, 0.35, 0.38, 1)
                love.graphics.print(line_str, start_x, draw_y, 0, sc, sc)

                if sel_start and sel_end and sel_end > row_global_start and sel_start < row_global_end then
                    local local_sel_s = math.max(0, sel_start - row_global_start)
                    local local_sel_e = math.min(line_len, sel_end - row_global_start)

                    local b_s = utf8.offset(line_str, local_sel_s + 1)
                    local b_e = utf8.offset(line_str, local_sel_e + 1)
                    local before_str = b_s and line_str:sub(1, b_s - 1) or ""
                    local sel_str    = (b_s and b_e) and line_str:sub(b_s, b_e - 1) or (b_s and line_str:sub(b_s) or "")

                    local ok1, w_before = pcall(self.font.getWidth, self.font, before_str)
                    local sx = start_x + (ok1 and w_before or 0) * sc

                    love.graphics.setColor(0.03, 0.004, 0.006, 1.0)
                    love.graphics.print(sel_str, sx, draw_y, 0, sc, sc)
                end

                local on_this_line = (target_len >= prev_chars and target_len < prev_chars + line_len)
                    or (row_idx == #wrapped_input and target_len >= prev_chars + line_len)

                if show_cursor and on_this_line then
                    local local_idx = math.max(0, math.min(line_len, target_len - prev_chars))
                    local byte_end = utf8.offset(line_str, local_idx + 1)
                    local prefix = byte_end and line_str:sub(1, byte_end - 1) or line_str
                    local ok, w = pcall(self.font.getWidth, self.font, prefix)
                    local cursor_x = start_x + (ok and w or 0) * sc

                    if is_at_end then
                        love.graphics.setColor(1.0, 0.35, 0.38, 1)
                        love.graphics.print("_", cursor_x, draw_y, 0, sc, sc)
                    else
                        love.graphics.setColor(1.0, 0.85, 0.85, 0.95)
                        love.graphics.rectangle("fill", cursor_x - 1, draw_y + 1, 2, 14 * sc)
                    end
                end
            end

            if self.is_mobile and not self.mobile_kbd_open and self.current_input == "" then
                local hint_text = "[TAP HERE TO TYPE]"
                local prompt_w = self.font:getWidth(self:getPrompt() .. "_") * sc
                local hx = start_x + prompt_w + 10
                local hy = inline_y

                local pulse = (math.sin(self.timer * 0.12) + 1) * 0.5
                local alpha = 0.35 + pulse * 0.65

                love.graphics.setColor(0.25, 0.03, 0.04, 0.7 * alpha)
                love.graphics.rectangle("fill", hx - 4, hy - 1, self.font:getWidth(hint_text) * sc + 8, 17 * sc)

                love.graphics.setLineWidth(1)
                love.graphics.setColor(1.0, 0.35, 0.38, alpha)
                love.graphics.rectangle("line", hx - 4, hy - 1, self.font:getWidth(hint_text) * sc + 8, 17 * sc)

                love.graphics.setColor(1.0, 0.75, 0.75, alpha)
                love.graphics.print(hint_text, hx, hy, 0, sc, sc)
            end
        end
    end

    love.graphics.setScissor()

    local max_vis = self.visible_lines - 1
    if total > max_vis then
        local bar_x = SCREEN_WIDTH - 14
        local bar_h = view_h
        local thumb_h = math.max(16, bar_h * (max_vis / total))
        local max_scroll = total - max_vis
        local progress = 1 - (self.scroll_offset / max_scroll)
        local thumb_y = start_y + (bar_h - thumb_h) * progress

        local mx, my = Input.getMousePosition()
        local hovered = (mx >= bar_x - 10 and mx <= bar_x + 14 and my >= start_y and my <= start_y + bar_h)

        love.graphics.setColor(0.35, 0.06, 0.08, 0.55)
        love.graphics.rectangle("fill", bar_x, start_y, 5, bar_h)

        if self.dragging_scrollbar or hovered then
            love.graphics.setColor(1.0, 0.55, 0.55, 1.0)
        else
            love.graphics.setColor(1.0, 0.3, 0.32, 0.85)
        end
        love.graphics.rectangle("fill", bar_x, thumb_y, 5, thumb_h)
    end
end

function Console:onRemove(parent)
    if self.is_mobile then
        love.keyboard.setTextInput(false)
    end
    if self.ready_for_input then
        TextInput.endInput()
    end
    if self.loading_source then
        self.loading_source:stop()
        self.loading_source = nil
    end
    if not self.launching then
        if self.prev_window_title then
            love.window.setTitle(self.prev_window_title)
        end
        if self.prev_window_icon then
            love.window.setIcon(self.prev_window_icon)
        end
    end
    love.wheelmoved = self.prev_wheelmoved
    if self.crt_fx then
        self:removeFX(self.crt_fx)
        self.crt_fx = nil
    end
    if self.activation_source then
        self.activation_source:stop()
        self.activation_source = nil
    end
    if Game.world and Game.world.music and Game.world.music.current == "Terminal" then
        Game.world.music:stop()
    end

    if Game.world and Game.world.music then
        if Game.world.music.current == "Terminal" then
            Game.world.music:stop()
        end
        if not self.launching and self.prev_room_music then
            Game.world.music:play(self.prev_room_music)
        end
    end

    super.onRemove(self)
end

return Console
