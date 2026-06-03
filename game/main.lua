-- ============================================
-- PAC-MAN PREMIUM - VERSÃO REFATORADA
-- COM MELHORIAS NO MAPA
-- ============================================

require("constants")
require("utils")

local Maze = require("maze")
local Player = require("player")
local Ghost = require("ghost")
local Audio = require("audio")
local ScreenManager = require("screens")

-- Variáveis globais do jogo
local maze = nil
local player = nil
local ghosts = {}
local audio = nil
local screenManager = nil
local gameState = GAME_STATES.PLAYING
local powerModeActive = false
local powerModeTime = 0

-- Fontes
local smallFont = nil
local mediumFont = nil
local largeFont = nil

function love.load()
    love.window.setTitle("Pac-Man Premium")
    love.window.setMode(WINDOW_WIDTH, WINDOW_HEIGHT)
    love.window.setVSync(1)

    -- Criar fontes
    smallFont = love.graphics.newFont(14)
    mediumFont = love.graphics.newFont(20)
    largeFont = love.graphics.newFont(48)

    -- Inicializar gerenciador de telas
    screenManager = ScreenManager:new()

    -- Inicializar componentes do jogo (mas não começar ainda)
    maze = Maze
    maze:saveOriginal()
    maze:loadItemSprites() -- Carregar sprites dos itens

    player = Player:new(maze)
    player:loadSprites()

    ghosts = {
        Ghost:new(9, 7, { 1, 0, 0, 1 }, "Blinky", maze),
        Ghost:new(9, 8, { 1, 0.5, 0, 1 }, "Clyde", maze),
        Ghost:new(8, 7, { 0, 1, 1, 1 }, "Inky", maze),
        Ghost:new(10, 7, { 1, 0.8, 0.8, 1 }, "Pinky", maze)
    }

    audio = Audio:new()

    print("=== PAC-MAN PREMIUM COM MELHORIAS ===")
    print("Novas features: Túneis, Bônus, Itens Especiais e Paredes Destrutíveis!")
    print("Tela de início carregada!")
    print("Pressione ENTER para começar")
end

function startGame()
    print("Iniciando jogo...")

    -- Resetar tudo
    maze:reset()
    player:reset()

    for _, ghost in ipairs(ghosts) do
        ghost:reset()
    end

    gameState = GAME_STATES.PLAYING
    powerModeActive = false
    powerModeTime = 0

    -- Tocar música
    if audio then
        audio:playMusic()
    end

    print("Jogo iniciado! Dots: " .. maze.dotsRemaining)
end

function resetGame()
    print("Resetando jogo...")

    maze:reset()
    player:reset()

    for _, ghost in ipairs(ghosts) do
        ghost:reset()
    end

    gameState = GAME_STATES.PLAYING
    powerModeActive = false
    powerModeTime = 0

    if audio then
        audio:stopMusic()
        audio:playMusic()
    end

    print("Jogo reiniciado! Dots: " .. maze.dotsRemaining)
end

function checkCollisions()
    for _, ghost in ipairs(ghosts) do
        if player.gridX == ghost.gridX and player.gridY == ghost.gridY then
            if not player.invincible then
                if ghost.scared then
                    ghost:reset()
                    player.score = player.score + 200
                    audio:playEatGhost()
                    print("👻 Fantasma comido! +200 pontos")
                else
                    player.lives = player.lives - 1
                    player.invincible = true
                    player.invincibleTimer = 2.0
                    audio:playDeath()
                    print("💔 Vidas restantes: " .. player.lives)

                    if player.lives <= 0 then
                        gameState = GAME_STATES.GAME_OVER
                        audio:stopMusic()
                        print("GAME OVER!")
                    else
                        -- Resetar posições sem perder pontuação
                        player.gridX = 9
                        player.gridY = 13
                        player.realX, player.realY = gridToPixel(9, 13)
                        player.direction = "right"
                        player.nextDirection = "right"
                        powerModeActive = false
                        powerModeTime = 0

                        for _, g in ipairs(ghosts) do
                            g:reset()
                        end
                    end
                end
            end
        end
    end
end

function activatePowerMode()
    powerModeActive = true
    powerModeTime = 6.0
    for _, ghost in ipairs(ghosts) do
        ghost:setScared(6.0)
    end

    -- Quebrar paredes destrutíveis no power mode
    for _, wall in ipairs(maze.breakableWalls) do
        if not wall.broken then
            maze:breakWall(wall.x, wall.y)
        end
    end

    audio:playPower()
    print("⚡ POWER MODE ATIVADO! Paredes destrutíveis quebradas!")
end

function love.update(dt)
    if dt > 0.033 then dt = 0.033 end

    -- Atualizar gerenciador de telas
    if screenManager then
        screenManager:update(dt)
    end

    -- Só atualizar o jogo se estiver na tela de jogo
    if screenManager and screenManager.currentScreen == "playing" then
        if gameState == GAME_STATES.PLAYING then
            -- Atualizar itens especiais do mapa
            maze:updateSpecialItems(dt)

            player:update(dt,
                function() audio:playChomp() end,
                function() activatePowerMode() end
            )

            -- for _, ghost in ipairs(ghosts) do
            --     ghost:update(dt)
            -- end

            for _, ghost in ipairs(ghosts) do
                ghost:update(dt, player, player.direction)
            end

            -- Verificar teletransporte
            local newX, newY = maze:getTeleportPosition(player.gridX, player.gridY)
            if newX ~= player.gridX or newY ~= player.gridY then
                player.gridX = newX
                player.gridY = newY
                player.realX, player.realY = gridToPixel(player.gridX, player.gridY)
                print("🌀 Teletransporte! Indo para (" .. newX .. "," .. newY .. ")")
            end

            checkCollisions()

            if powerModeActive then
                powerModeTime = powerModeTime - dt
                if powerModeTime <= 0 then
                    powerModeActive = false
                end
            end

            if maze.dotsRemaining == 0 then
                gameState = GAME_STATES.WIN
                audio:stopMusic()
                print("🎉 VOCÊ VENCEU! 🎉")
            end
        end
    end
end

function love.keypressed(key)
    -- Tecla ESC sempre sai
    if key == "escape" then
        love.event.quit()
    end

    -- Gerenciar teclas da tela de início
    if screenManager and screenManager.currentScreen == "start" then
        local shouldStart = screenManager:keypressed(key)
        if shouldStart then
            startGame()
        end
        return
    end

    -- Teclas do jogo (só funcionam quando o jogo está rodando)
    if screenManager and screenManager.currentScreen == "playing" then
        if gameState == GAME_STATES.PLAYING then
            if key == "right" or key == "d" then
                player:setDirection("right")
            elseif key == "left" or key == "a" then
                player:setDirection("left")
            elseif key == "down" or key == "s" then
                player:setDirection("down")
            elseif key == "up" or key == "w" then
                player:setDirection("up")
            end
        end

        -- Tecla R para reiniciar
        if key == "r" or key == "R" then
            print("Tecla R pressionada - Reiniciando...")
            resetGame()
        end

        -- Tecla M para música
        if key == "m" or key == "M" then
            print("Tecla M pressionada - Alternando música...")
            if audio then
                audio:toggleMusic()
            end
        end

        -- Tecla ENTER para voltar ao menu
        if key == "return" or key == "kpenter" then
            print("Voltando para o menu...")
            screenManager.currentScreen = "start"
            gameState = GAME_STATES.PLAYING
            audio:stopMusic()
            player:reset()
        end
    end

    -- Voltar para tela de início após game over ou vitória
    if (gameState == GAME_STATES.GAME_OVER or gameState == GAME_STATES.WIN) and (key == "return" or key == "kpenter") then
        screenManager.currentScreen = "start"
        gameState = GAME_STATES.PLAYING
        player:reset()
        audio:stopMusic()
        print("Voltando para tela de início...")
    end
end

function drawGhosts()
    for _, ghost in ipairs(ghosts) do
        ghost:draw()
    end
end

function drawUI()
    love.graphics.setFont(mediumFont)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print("SCORE: " .. player.score, 10, 10)
    love.graphics.print("DOTS: " .. maze.dotsRemaining, 10, 40)

    -- Mostrar contagem de bônus coletados
    local bonusCollected = 0
    for _, zone in ipairs(maze.bonusZones) do
        if zone.collected then bonusCollected = bonusCollected + 1 end
    end
    love.graphics.setFont(smallFont)
    love.graphics.setColor(1, 0.8, 0, 1)
    love.graphics.print("BONUS: " .. bonusCollected .. "/4", 10, 65)

    love.graphics.setFont(smallFont)
    love.graphics.setColor(0.7, 0.7, 0.7, 1)
    love.graphics.print("[M] Music  |  [R] Restart  |  [ESC] Quit", 10, WINDOW_HEIGHT - 25)
    love.graphics.print("[ENTER] Menu", 10, WINDOW_HEIGHT - 10)

    -- Vidas restantes
    for i = 1, player.lives do
        local hasSprite = player.sprites and player.sprites.right and #player.sprites.right > 0
        if hasSprite then
            local sprite = player.sprites.right[1]
            if sprite then
                love.graphics.setColor(1, 0.9, 0, 1)
                love.graphics.draw(sprite, WINDOW_WIDTH - 50 - i * 35, 18, 0, 0.4, 0.4)
            else
                love.graphics.setColor(1, 0.9, 0, 1)
                love.graphics.circle("fill", WINDOW_WIDTH - 50 - i * 35, 30, 12)
            end
        else
            love.graphics.setColor(1, 0.9, 0, 1)
            love.graphics.circle("fill", WINDOW_WIDTH - 50 - i * 35, 30, 12)
        end
    end

    -- Power mode overlay
    if powerModeActive then
        love.graphics.setColor(1, 0, 1, 0.2)
        love.graphics.rectangle("fill", 0, 0, WINDOW_WIDTH, WINDOW_HEIGHT)
        love.graphics.setFont(mediumFont)
        love.graphics.setColor(1, 0, 1, 1)
        love.graphics.print("⚡ POWER MODE ⚡", WINDOW_WIDTH / 2 - 80, 10)
        love.graphics.print(string.format("%.1f", powerModeTime), WINDOW_WIDTH / 2 - 20, 40)
    end

    -- Invencibilidade blink
    if player.invincible and math.floor(love.timer.getTime() * 10) % 2 == 0 then
        love.graphics.setColor(1, 1, 1, 0.3)
        love.graphics.rectangle("fill", 0, 0, WINDOW_WIDTH, WINDOW_HEIGHT)
    end

    -- Telas de fim de jogo
    if gameState == GAME_STATES.GAME_OVER then
        love.graphics.setFont(largeFont)
        love.graphics.setColor(1, 0, 0, 1)
        love.graphics.print("GAME OVER", WINDOW_WIDTH / 2 - 140, WINDOW_HEIGHT / 2 - 50)
        love.graphics.setFont(mediumFont)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print("Press [ENTER] for Menu", WINDOW_WIDTH / 2 - 100, WINDOW_HEIGHT / 2 + 20)
        love.graphics.print("Press [R] to restart", WINDOW_WIDTH / 2 - 85, WINDOW_HEIGHT / 2 + 50)
    elseif gameState == GAME_STATES.WIN then
        love.graphics.setFont(largeFont)
        love.graphics.setColor(0, 1, 0, 1)
        love.graphics.print("YOU WIN!", WINDOW_WIDTH / 2 - 100, WINDOW_HEIGHT / 2 - 50)
        love.graphics.setFont(mediumFont)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print("FINAL SCORE: " .. player.score, WINDOW_WIDTH / 2 - 90, WINDOW_HEIGHT / 2 + 20)
        love.graphics.print("Press [ENTER] for Menu", WINDOW_WIDTH / 2 - 100, WINDOW_HEIGHT / 2 + 50)
        love.graphics.print("Press [R] to restart", WINDOW_WIDTH / 2 - 85, WINDOW_HEIGHT / 2 + 80)
    end
end

function love.draw()
    if screenManager and screenManager.currentScreen == "start" then
        screenManager:draw()
    else
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.rectangle("fill", 0, 0, WINDOW_WIDTH, WINDOW_HEIGHT)

        maze:draw()
        drawGhosts()
        player:draw()
        drawUI()
    end
end

function love.quit()
    if audio and audio.backgroundMusic then
        audio.backgroundMusic:stop()
    end
end
