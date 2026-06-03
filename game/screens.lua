-- ============================================
-- GERENCIADOR DE TELAS
-- ============================================

local ScreenManager = {}
ScreenManager.__index = ScreenManager

function ScreenManager:new()
    local sm = {
        currentScreen = "start",  -- start, playing, gameOver, win
        selectedOption = 1,
        options = {"START GAME", "QUIT"},
        titlePulse = 0,
        starField = {},
        titleSprites = {
            pacman = nil,
            ghost = nil,
            strawberry = nil
        },
        floatingStrawberries = {}  -- Morangos flutuantes
    }
    setmetatable(sm, ScreenManager)
    
    -- Criar estrelas para o fundo
    for i = 1, 100 do
        table.insert(sm.starField, {
            x = math.random(WINDOW_WIDTH),
            y = math.random(WINDOW_HEIGHT),
            size = math.random(1, 3),
            speed = math.random(1, 3) / 10
        })
    end
    
    -- Criar morangos flutuantes
    for i = 1, 5 do
        table.insert(sm.floatingStrawberries, {
            x = math.random(WINDOW_WIDTH),
            y = math.random(WINDOW_HEIGHT),
            speed = math.random(20, 50) / 100,
            angle = math.random(0, 360),
            size = math.random(20, 40) / 100
        })
    end
    
    -- Carregar sprites para a tela de início
    sm:loadTitleSprites()
    
    return sm
end

function ScreenManager:loadTitleSprites()
    -- Carregar sprite do Pac-Man (right_2.png)
    if love.filesystem.getInfo("sprites/right_2.png") then
        self.titleSprites.pacman = love.graphics.newImage("sprites/right_2.png")
        print("✅ Sprite do Pac-Man carregado para tela de início")
    else
        print("⚠️ Sprite do Pac-Man não encontrado em sprites/right_2.png")
    end
    
    -- Carregar sprite do Fantasma Blinky
    if love.filesystem.getInfo("sprites/blinky.png") then
        self.titleSprites.ghost = love.graphics.newImage("sprites/blinky.png")
        print("✅ Sprite do Blinky carregado para tela de início")
    else
        print("⚠️ Sprite do Blinky não encontrado em sprites/blinky.png")
    end
    
    -- Carregar sprite do Morango
    if love.filesystem.getInfo("sprites/strawberry.png") then
        self.titleSprites.strawberry = love.graphics.newImage("sprites/strawberry.png")
        print("✅ Sprite do Morango carregado para tela de início")
    else
        print("⚠️ Sprite do Morango não encontrado em sprites/strawberry.png")
    end
end

function ScreenManager:update(dt)
    if self.currentScreen == "start" then
        self.titlePulse = self.titlePulse + dt * 3
        
        -- Atualizar estrelas
        for _, star in ipairs(self.starField) do
            star.y = star.y + star.speed
            if star.y > WINDOW_HEIGHT then
                star.y = 0
                star.x = math.random(WINDOW_WIDTH)
            end
        end
        
        -- Atualizar morangos flutuantes
        for _, strawberry in ipairs(self.floatingStrawberries) do
            strawberry.y = strawberry.y - strawberry.speed * 30 * dt
            strawberry.x = strawberry.x + math.sin(love.timer.getTime() * strawberry.speed) * 0.5
            strawberry.angle = strawberry.angle + dt * 50
            
            if strawberry.y < -50 then
                strawberry.y = WINDOW_HEIGHT + 50
                strawberry.x = math.random(WINDOW_WIDTH)
            end
            if strawberry.x < -50 then
                strawberry.x = WINDOW_WIDTH + 50
            elseif strawberry.x > WINDOW_WIDTH + 50 then
                strawberry.x = -50
            end
        end
    end
end

function ScreenManager:draw()
    if self.currentScreen == "start" then
        self:drawStartScreen()
    end
end

function ScreenManager:drawStartScreen()
    -- Fundo estrelado
    love.graphics.setColor(0, 0, 0.1, 1)
    love.graphics.rectangle("fill", 0, 0, WINDOW_WIDTH, WINDOW_HEIGHT)
    
    -- Desenhar estrelas
    for _, star in ipairs(self.starField) do
        local brightness = 0.5 + math.sin(love.timer.getTime() * star.speed) * 0.3
        love.graphics.setColor(brightness, brightness, brightness, 1)
        love.graphics.circle("fill", star.x, star.y, star.size)
    end
    
    -- Desenhar morangos flutuantes (decoração)
    if self.titleSprites.strawberry then
        for _, strawberry in ipairs(self.floatingStrawberries) do
            love.graphics.setColor(1, 1, 1, 0.3)
            love.graphics.draw(self.titleSprites.strawberry, 
                strawberry.x, strawberry.y, 
                strawberry.angle, strawberry.size, strawberry.size)
        end
    end
    
    -- Efeito de gradiente
    for i = 0, WINDOW_HEIGHT, 2 do
        local alpha = 1 - (i / WINDOW_HEIGHT) * 0.8
        love.graphics.setColor(0, 0, 0.2, alpha * 0.3)
        love.graphics.line(0, i, WINDOW_WIDTH, i)
    end
    
    -- Título do jogo com efeito pulsante
    local pulse = math.sin(self.titlePulse) * 0.1 + 0.9
    local titleSize = 72 * pulse
    
    love.graphics.setFont(love.graphics.newFont(titleSize))
    
    -- Sombra do título
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.print("PAC-MAN", WINDOW_WIDTH/2 - 140 + 4, WINDOW_HEIGHT/3 + 4)
    love.graphics.print("PREMIUM", WINDOW_WIDTH/2 - 120 + 4, WINDOW_HEIGHT/3 + 70 + 4)
    
    -- Título principal
    love.graphics.setColor(1, 0.9, 0, 1)
    love.graphics.print("PAC-MAN", WINDOW_WIDTH/2 - 140, WINDOW_HEIGHT/3)
    
    love.graphics.setColor(1, 0.5, 0, 1)
    love.graphics.print("PREMIUM", WINDOW_WIDTH/2 - 120, WINDOW_HEIGHT/3 + 70)
    
    -- Linha decorativa
    love.graphics.setLineWidth(3)
    love.graphics.setColor(1, 0.8, 0, 0.8)
    love.graphics.line(WINDOW_WIDTH/2 - 150, WINDOW_HEIGHT/3 + 130, 
                       WINDOW_WIDTH/2 + 150, WINDOW_HEIGHT/3 + 130)
    love.graphics.line(WINDOW_WIDTH/2 - 150, WINDOW_HEIGHT/3 + 133, 
                       WINDOW_WIDTH/2 + 150, WINDOW_HEIGHT/3 + 133)
    
    -- Desenhar Pac-Man animado usando sprite
    local pacX = WINDOW_WIDTH/2 - 180
    local pacY = WINDOW_HEIGHT/3 + 35
    
    if self.titleSprites.pacman then
        -- Usar sprite do Pac-Man
        local sw, sh = self.titleSprites.pacman:getDimensions()
        local scale = 50 / sw
        love.graphics.setColor(1, 0.9, 0, 1)
        love.graphics.draw(self.titleSprites.pacman, pacX - 25, pacY - 25, 0, scale, scale)
    else
        -- Fallback: desenho geométrico
        local mouthAngle = math.pi/4 + math.sin(love.timer.getTime() * 15) * math.pi/6
        love.graphics.setColor(1, 0.9, 0, 1)
        love.graphics.arc("fill", "pie", pacX, pacY, 25, -mouthAngle/2, mouthAngle/2)
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.circle("fill", pacX + 8, pacY - 5, 4)
    end
    
    -- Desenhar Fantasma Blinky
    local ghostX = WINDOW_WIDTH/2 + 160
    local ghostY = WINDOW_HEIGHT/3 + 35
    
    if self.titleSprites.ghost then
        -- Usar sprite do Blinky
        local sw, sh = self.titleSprites.ghost:getDimensions()
        local scale = 50 / sw
        love.graphics.setColor(1, 1, 1, 1)  -- Cor original do sprite
        love.graphics.draw(self.titleSprites.ghost, ghostX - 25, ghostY - 25, 0, scale, scale)
    else
        -- Fallback: desenho geométrico
        love.graphics.setColor(1, 0, 0, 1)
        love.graphics.circle("fill", ghostX, ghostY - 10, 15)
        love.graphics.rectangle("fill", ghostX - 15, ghostY - 10, 30, 20)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.circle("fill", ghostX - 6, ghostY - 10, 5)
        love.graphics.circle("fill", ghostX + 6, ghostY - 10, 5)
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.circle("fill", ghostX - 5, ghostY - 11, 2)
        love.graphics.circle("fill", ghostX + 7, ghostY - 11, 2)
    end
    
    -- Menu de opções
    love.graphics.setFont(love.graphics.newFont(28))
    for i, option in ipairs(self.options) do
        if i == self.selectedOption then
            -- Opção selecionada (piscante)
            local blink = math.sin(love.timer.getTime() * 5) > 0
            if blink then
                love.graphics.setColor(1, 1, 0, 1)
            else
                love.graphics.setColor(1, 0.5, 0, 1)
            end
            love.graphics.print("> " .. option, WINDOW_WIDTH/2 - 80, WINDOW_HEIGHT/2 + 50 + (i-1) * 40)
        else
            love.graphics.setColor(0.8, 0.8, 0.8, 1)
            love.graphics.print("  " .. option, WINDOW_WIDTH/2 - 80, WINDOW_HEIGHT/2 + 50 + (i-1) * 40)
        end
    end
    
    -- Morango decorativo no menu
    if self.titleSprites.strawberry then
        love.graphics.setColor(1, 1, 1, 0.8)
        love.graphics.draw(self.titleSprites.strawberry, 
            WINDOW_WIDTH/2 - 120, WINDOW_HEIGHT/2 + 55, 
            0, 0.3, 0.3)
        love.graphics.draw(self.titleSprites.strawberry, 
            WINDOW_WIDTH/2 + 70, WINDOW_HEIGHT/2 + 55, 
            0, 0.3, 0.3)
    end
    
    -- Instruções (usando texto legível)
    love.graphics.setFont(love.graphics.newFont(16))
    love.graphics.setColor(0.7, 0.7, 0.7, 1)
    
    -- Setas do teclado
    love.graphics.print("USE  W  AND  S  TO NAVIGATE", WINDOW_WIDTH/2 - 135, WINDOW_HEIGHT - 70)
    love.graphics.print("PRESS  ENTER  TO SELECT", WINDOW_WIDTH/2 - 110, WINDOW_HEIGHT - 45)
    

    
    -- Versão
    love.graphics.setFont(love.graphics.newFont(12))
    love.graphics.setColor(0.3, 0.3, 0.3, 1)
    love.graphics.print("v2.0 - Premium Edition", WINDOW_WIDTH - 130, WINDOW_HEIGHT - 20)
    
    -- Crédito dos sprites
    love.graphics.setFont(love.graphics.newFont(10))
    love.graphics.setColor(0.2, 0.2, 0.2, 1)
    love.graphics.print("Sprites: Pac-Man, Blinky & Strawberry", 10, WINDOW_HEIGHT - 15)
end

function ScreenManager:keypressed(key)
    if self.currentScreen == "start" then
        if key == "up" or key == "w" then
            self.selectedOption = self.selectedOption - 1
            if self.selectedOption < 1 then
                self.selectedOption = #self.options
            end
            -- Som de navegação (opcional)
            -- audio:playChomp()
        elseif key == "down" or key == "s" then
            self.selectedOption = self.selectedOption + 1
            if self.selectedOption > #self.options then
                self.selectedOption = 1
            end
            -- Som de navegação (opcional)
            -- audio:playChomp()
        elseif key == "return" or key == "kpenter" then
            if self.selectedOption == 1 then
                self.currentScreen = "playing"
                return true  -- Iniciar jogo
            elseif self.selectedOption == 2 then
                love.event.quit()
            end
        end
    end
    return false
end

function ScreenManager:startGame()
    self.currentScreen = "playing"
end

function ScreenManager:gameOver()
    self.currentScreen = "gameOver"
end

function ScreenManager:win()
    self.currentScreen = "win"
end

return ScreenManager