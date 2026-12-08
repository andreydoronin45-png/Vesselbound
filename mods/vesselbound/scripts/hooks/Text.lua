local Text, super = HookSystem.hookScript(Text)

local tremor_phase = 0
local last_kris_source = nil

local function playShakyKrisVoice(sound_name, volume)
    tremor_phase = tremor_phase + 2.2

    local wave_tremor = math.sin(tremor_phase * 2.8) * 0.09
    local jitter = MathUtils.random(-0.06, 0.07)

    local crack = 0
    local roll = MathUtils.random()
    if roll < 0.25 then
        crack = 0.12  
    elseif roll > 0.85 then
        crack = -0.05 
    end

    local pitch = MathUtils.clamp(1.02 + wave_tremor + jitter + crack, 0.90, 1.22)
    local vol = (volume or 1.0) * MathUtils.random(0.75, 1.0)

    if last_kris_source then
        last_kris_source:stop()
    end

    local orig_play = Assets._orig_playSound or Assets.playSound
    local snd = orig_play(sound_name, vol, pitch)
    last_kris_source = snd
    return snd
end

if not Assets._kris_voice_hooked then
    Assets._kris_voice_hooked = true
    Assets._orig_playSound = Assets.playSound

    Utils.hook(Assets, "playSound", function(orig, sound, volume, pitch)
        if sound == "voice/kris" then
            return playShakyKrisVoice(sound, volume)
        end
        return orig(sound, volume, pitch)
    end)

    if Assets.stopAndPlaySound then
        Utils.hook(Assets, "stopAndPlaySound", function(orig, sound, volume, pitch)
            if sound == "voice/kris" then
                return playShakyKrisVoice(sound, volume)
            end
            return orig(sound, volume, pitch)
        end)
    end
end

function Text:playTextSound(current_node)
    local voice = self.voice
    if current_node and current_node.voice then
        voice = current_node.voice
    end

    if voice == "kris" then
        playShakyKrisVoice("voice/kris", 1.0)
        return
    end

    super.playTextSound(self, current_node)
end

return Text
