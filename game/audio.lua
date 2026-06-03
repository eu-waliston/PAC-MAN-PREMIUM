-- ============================================
-- GERENCIAMENTO DE ÁUDIO
-- ============================================

local Audio = {}
Audio.__index = Audio

function Audio:createBeepSound(frequency, duration)
    local samples = math.floor(44100 * duration)
    local sample = love.sound.newSoundData(samples, 44100, 16, 1)
    for i = 1, samples do
        local t = i / 44100
        local value = math.sin(t * 2 * math.pi * frequency) * 0.3
        -- Envelope de decaimento rápido
        local envelope = math.exp(-t * 20)
        sample:setSample(i - 1, value * envelope)
    end
    return love.audio.newSource(sample)
end

function Audio:createMusic()
    local duration = 2.0  -- 2 segundos de música loopada
    local samples = math.floor(44100 * duration)
    local sample = love.sound.newSoundData(samples, 44100, 16, 1)
    
    for i = 1, samples do
        local t = i / 44100
        -- Melodia simples
        local freq = 262  -- C4
        if t % 0.5 < 0.25 then
            freq = 330  -- E4
        end
        local value = math.sin(t * 2 * math.pi * freq) * 0.15
        sample:setSample(i - 1, value)
    end
    
    local source = love.audio.newSource(sample)
    source:setLooping(true)
    source:setVolume(0.3)
    return source
end

function Audio:new()
    local audio = {
        backgroundMusic = nil,
        chomp = nil,
        power = nil,
        eatGhost = nil,
        death = nil
    }
    setmetatable(audio, Audio)
    
    audio.backgroundMusic = audio:createMusic()
    audio.chomp = audio:createBeepSound(880, 0.05)
    audio.power = audio:createBeepSound(440, 0.3)
    audio.eatGhost = audio:createBeepSound(660, 0.2)
    audio.death = audio:createBeepSound(220, 0.5)
    
    return audio
end

function Audio:playChomp()
    if self.chomp then 
        self.chomp:stop()
        self.chomp:play() 
    end
end

function Audio:playPower()
    if self.power then 
        self.power:stop()
        self.power:play() 
    end
end

function Audio:playEatGhost()
    if self.eatGhost then 
        self.eatGhost:stop()
        self.eatGhost:play() 
    end
end

function Audio:playDeath()
    if self.death then 
        self.death:stop()
        self.death:play() 
    end
end

function Audio:toggleMusic()
    print("ToggleMusic chamado")  -- Debug
    if self.backgroundMusic then
        if self.backgroundMusic:isPlaying() then
            print("Pausando música")
            self.backgroundMusic:pause()
        else
            print("Tocando música")
            self.backgroundMusic:play()
        end
    else
        print("Erro: backgroundMusic é nil")
    end
end

function Audio:stopMusic()
    if self.backgroundMusic then
        self.backgroundMusic:stop()
    end
end

function Audio:playMusic()
    if self.backgroundMusic then
        self.backgroundMusic:play()
    end
end

function Audio:pauseMusic()
    if self.backgroundMusic then
        self.backgroundMusic:pause()
    end
end

return Audio