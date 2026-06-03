-- ============================================
-- GERENCIAMENTO DO LABIRINTO
-- MAPA COM MELHORIAS: TÚNEIS, BÔNUS E ITENS
-- ============================================

local Maze = {}

-- MAPA TEMÁTICO
Maze.layout = {
    -- 1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}, -- 1
    {1, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 1}, -- 2
    {1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1}, -- 3
    {1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1}, -- 4
    {1, 0, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 0, 1}, -- 5
    {1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1}, -- 6
    {1, 0, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 0, 1}, -- 7
    {1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1}, -- 8
    {1, 0, 1, 1, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 1, 1, 1, 0, 1}, -- 9
    {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}, -- 10 Túnel
    {1, 0, 1, 1, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 1, 1, 1, 0, 1}, -- 11
    {1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1}, -- 12
    {1, 0, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 0, 1}, -- 13
    {1, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 1}, -- 14
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}  -- 15
}

Maze.original = {}
Maze.dotsRemaining = 0

-- ===== NOVAS FEATURES =====

-- Túneis de teletransporte (coordenadas)
Maze.tunnels = {
    {x = 1, y = 10, targetX = 19, targetY = 10},  -- Esquerda -> Direita
    {x = 19, y = 10, targetX = 1, targetY = 10}    -- Direita -> Esquerda
}

-- Zonas de bônus especiais
Maze.bonusZones = {
    {x = 10, y = 4, points = 100, collected = false, color = {1, 0.8, 0}},
    {x = 5, y = 8, points = 200, collected = false, color = {1, 0.5, 0}},
    {x = 15, y = 8, points = 150, collected = false, color = {1, 0.2, 0.8}},
    {x = 10, y = 12, points = 250, collected = false, color = {0.2, 1, 0.2}}
}

-- Itens colecionáveis especiais
Maze.specialItems = {
    {type = "cherry", points = 100, sprite = nil, x = 0, y = 0, active = false, timer = 0, color = {1, 0.2, 0.2}},
    {type = "strawberry", points = 200, sprite = nil, x = 0, y = 0, active = false, timer = 0, color = {1, 0.4, 0.6}},
    {type = "orange", points = 300, sprite = nil, x = 0, y = 0, active = false, timer = 0, color = {1, 0.6, 0}},
    {type = "apple", points = 400, sprite = nil, x = 0, y = 0, active = false, timer = 0, color = {0.2, 1, 0.2}},
    {type = "melon", points = 500, sprite = nil, x = 0, y = 0, active = false, timer = 0, color = {0.2, 0.8, 0.2}}
}

-- Paredes destrutíveis (para power mode)
Maze.breakableWalls = {
    {x = 10, y = 6, broken = false},
    {x = 10, y = 10, broken = false},
    {x = 5, y = 10, broken = false},
    {x = 15, y = 10, broken = false}
}

-- Controles de tempo
Maze.itemSpawnTimer = 0
Maze.itemSpawnDelay = 15  -- Spawn a cada 15 segundos

-- Carregar sprites dos itens
function Maze:loadItemSprites()
    local items = {"cherry", "strawberry", "orange", "apple", "melon"}
    for _, itemType in ipairs(items) do
        if love.filesystem.getInfo("sprites/" .. itemType .. ".png") then
            for _, item in ipairs(self.specialItems) do
                if item.type == itemType then
                    item.sprite = love.graphics.newImage("sprites/" .. itemType .. ".png")
                    print("✅ Sprite carregado: " .. itemType)
                end
            end
        end
    end
end

-- Verificar se está em um túnel
function Maze:isInTunnel(x, y)
    for _, tunnel in ipairs(self.tunnels) do
        if x == tunnel.x and y == tunnel.y then
            return true
        end
    end
    return false
end

-- Obter posição de teletransporte
function Maze:getTeleportPosition(x, y)
    for _, tunnel in ipairs(self.tunnels) do
        if x == tunnel.x and y == tunnel.y then
            return tunnel.targetX, tunnel.targetY
        end
    end
    return x, y
end

-- Verificar se pode mover (incluindo túneis)
function Maze:canMove(gridX, gridY, direction)
    local newX, newY = gridX, gridY
    if direction == "right" then newX = gridX + 1
    elseif direction == "left" then newX = gridX - 1
    elseif direction == "down" then newY = gridY + 1
    elseif direction == "up" then newY = gridY - 1
    end
    
    -- Verificar túneis (permitir entrar nos túneis)
    if self:isInTunnel(newX, newY) then
        return true
    end
    
    if newX < 1 or newX > GRID_WIDTH or newY < 1 or newY > GRID_HEIGHT then
        return false
    end
    
    -- Verificar se é parede destrutível (ainda não quebrada)
    for _, wall in ipairs(self.breakableWalls) do
        if not wall.broken and newX == wall.x and newY == wall.y then
            return false
        end
    end
    
    return self.layout[newY][newX] ~= 1
end

-- Quebrar parede (power mode)
function Maze:breakWall(x, y)
    for _, wall in ipairs(self.breakableWalls) do
        if not wall.broken and x == wall.x and y == wall.y then
            wall.broken = true
            self.layout[y][x] = 0  -- Transformar em caminho
            print("🚧 Parede quebrada em (" .. x .. "," .. y .. ")")
            return true
        end
    end
    return false
end

-- Verificar zona de bônus (retorna pontos ou 0)
function Maze:checkBonusZone(x, y)
    for _, zone in ipairs(self.bonusZones) do
        if not zone.collected and x == zone.x and y == zone.y then
            return zone.points
        end
    end
    return 0
end

-- Verificar se posição tem bônus coletado
function Maze:isBonusZoneCollected(x, y)
    for _, zone in ipairs(self.bonusZones) do
        if x == zone.x and y == zone.y then
            return zone.collected
        end
    end
    return false
end

-- Spawnar item especial
function Maze:spawnSpecialItem()
    local availableItems = {}
    for _, item in ipairs(self.specialItems) do
        if not item.active then
            table.insert(availableItems, item)
        end
    end
    
    if #availableItems == 0 then return end
    
    local item = availableItems[math.random(#availableItems)]
    
    -- Encontrar posição vazia
    local emptySpots = {}
    for y = 1, GRID_HEIGHT do
        for x = 1, GRID_WIDTH do
            local cell = self.layout[y][x]
            -- Verificar se é caminho livre (0 ou 3) e não é parede
            if (cell == 0 or cell == 3) and not self:isWall(x, y) then
                -- Verificar se não tem bônus na posição
                local hasBonus = self:checkBonusZone(x, y) > 0
                -- Verificar se não é zona de bônus já coletada
                local isBonusCollected = self:isBonusZoneCollected(x, y)
                
                if not hasBonus and not isBonusCollected then
                    -- Verificar se não tem item já na posição
                    local hasItem = false
                    for _, existingItem in ipairs(self.specialItems) do
                        if existingItem.active and existingItem.x == x and existingItem.y == y then
                            hasItem = true
                            break
                        end
                    end
                    if not hasItem then
                        table.insert(emptySpots, {x = x, y = y})
                    end
                end
            end
        end
    end
    
    if #emptySpots > 0 then
        local spot = emptySpots[math.random(#emptySpots)]
        item.x = spot.x
        item.y = spot.y
        item.active = true
        item.timer = 10  -- Dura 10 segundos
        print("🍎 Item especial spawnado: " .. item.type .. " em (" .. item.x .. "," .. item.y .. ")")
    end
end

-- Atualizar itens especiais
function Maze:updateSpecialItems(dt)
    -- Atualizar timers dos itens ativos
    for _, item in ipairs(self.specialItems) do
        if item.active then
            item.timer = item.timer - dt
            if item.timer <= 0 then
                item.active = false
                print("⏰ Item desapareceu: " .. item.type)
            end
        end
    end
    
    -- Spawnar item aleatório
    self.itemSpawnTimer = self.itemSpawnTimer + dt
    if self.itemSpawnTimer >= self.itemSpawnDelay then
        self.itemSpawnTimer = 0
        self:spawnSpecialItem()
    end
end

-- Coletar item especial
function Maze:collectSpecialItem(x, y)
    for _, item in ipairs(self.specialItems) do
        if item.active and x == item.x and y == item.y then
            item.active = false
            return item.points, item.type
        end
    end
    return 0, nil
end

-- Resetar todas as melhorias
function Maze:resetFeatures()
    -- Resetar zonas de bônus
    for _, zone in ipairs(self.bonusZones) do
        zone.collected = false
    end
    
    -- Resetar paredes destrutíveis
    for _, wall in ipairs(self.breakableWalls) do
        if wall.broken then
            wall.broken = false
            self.layout[wall.y][wall.x] = 1  -- Restaurar parede
        end
    end
    
    -- Resetar itens especiais
    for _, item in ipairs(self.specialItems) do
        item.active = false
        item.timer = 0
    end
    
    self.itemSpawnTimer = 0
end

-- Identificar tema de cada posição
function Maze:getTheme(x, y)
    if y == 2 or y == 14 then return "portal" end
    if y >= 3 and y <= 5 then return "fire" end
    if y >= 6 and y <= 7 then return "water" end
    if y >= 8 and y <= 9 then return "forest" end
    if y >= 10 and y <= 12 then return "electric" end
    if y == 13 then return "crystal" end
    if y == 1 or y == 15 then return "wall" end
    return "normal"
end

-- Verificar se uma célula é parede
function Maze:isWall(gridX, gridY)
    if gridX < 1 or gridX > GRID_WIDTH or gridY < 1 or gridY > GRID_HEIGHT then
        return true
    end
    
    -- Verificar paredes destrutíveis
    for _, wall in ipairs(self.breakableWalls) do
        if not wall.broken and gridX == wall.x and gridY == wall.y then
            return true
        end
    end
    
    return self.layout[gridY][gridX] == 1
end

-- Salvar mapa original
function Maze:saveOriginal()
    for y = 1, GRID_HEIGHT do
        self.original[y] = {}
        for x = 1, GRID_WIDTH do
            self.original[y][x] = self.layout[y][x]
        end
    end
end

-- Resetar mapa completo
function Maze:reset()
    for y = 1, GRID_HEIGHT do
        for x = 1, GRID_WIDTH do
            self.layout[y][x] = self.original[y][x]
        end
    end
    self:resetFeatures()
    self.dotsRemaining = countDots(self.layout)
end

-- Comer ponto com efeitos temáticos e bônus
function Maze:eatDot(x, y, scoreCallback)
    local cell = self.layout[y][x]
    local theme = self:getTheme(x, y)
    
    -- Verificar zona de bônus primeiro
    local bonusPoints = self:checkBonusZone(x, y)
    if bonusPoints > 0 then
        -- Marcar como coletado
        for _, zone in ipairs(self.bonusZones) do
            if not zone.collected and x == zone.x and y == zone.y then
                zone.collected = true
                break
            end
        end
        if scoreCallback then scoreCallback(bonusPoints) end
        print("⭐ Bônus especial! +" .. bonusPoints .. " pontos!")
        return "bonus", theme, bonusPoints
    end
    
    -- Verificar item especial
    local itemPoints, itemType = self:collectSpecialItem(x, y)
    if itemPoints > 0 then
        if scoreCallback then scoreCallback(itemPoints) end
        print("🍎 Item coletado: " .. itemType .. "! +" .. itemPoints .. " pontos!")
        return "item", theme, itemPoints, itemType
    end
    
    if cell == 0 then
        self.layout[y][x] = 2
        local points = 10
        
        -- Bônus por tema
        if theme == "fire" then points = 15
        elseif theme == "water" then points = 12
        elseif theme == "forest" then points = 20
        elseif theme == "electric" then points = 25
        elseif theme == "crystal" then points = 30
        end
        
        if scoreCallback then scoreCallback(points) end
        self.dotsRemaining = self.dotsRemaining - 1
        return "dot", theme, points
        
    elseif cell == 3 then
        self.layout[y][x] = 2
        if scoreCallback then scoreCallback(50) end
        self.dotsRemaining = self.dotsRemaining - 1
        return "power", theme, 50
    end
    return nil
end

-- Desenhar labirinto completo
function Maze:draw()
    for y = 1, GRID_HEIGHT do
        for x = 1, GRID_WIDTH do
            local cell = self.layout[y][x]
            local px = (x - 1) * GRID_SIZE
            local py = (y - 1) * GRID_SIZE
            local theme = self:getTheme(x, y)
            
            -- Verificar se é parede destrutível
            local isBreakable = false
            for _, wall in ipairs(self.breakableWalls) do
                if not wall.broken and x == wall.x and y == wall.y then
                    isBreakable = true
                    break
                end
            end
            
            if cell == 1 or isBreakable then
                self:drawWall(px, py, theme, isBreakable)
            elseif cell == 0 then
                self:drawDot(px, py, theme)
            elseif cell == 3 then
                self:drawPowerPellet(px, py, theme)
            end
        end
    end
    
    -- Desenhar zonas de bônus
    self:drawBonusZones()
    
    -- Desenhar itens especiais
    self:drawSpecialItems()
    
    -- Desenhar decorações temáticas
    self:drawThemeDecorations()
end

-- Desenhar paredes (incluindo destrutíveis)
function Maze:drawWall(px, py, theme, isBreakable)
    if isBreakable then
        -- Parede destrutível (aparência diferente)
        local pulse = math.sin(love.timer.getTime() * 5) * 0.3 + 0.5
        love.graphics.setColor(0.5, 0.3, 0.1, 1)
        love.graphics.rectangle("fill", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        love.graphics.setColor(0.8, 0.5, 0.2, pulse)
        love.graphics.rectangle("line", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        love.graphics.setColor(1, 0.8, 0, 0.5)
        love.graphics.print("💥", px + GRID_SIZE/2 - 8, py + GRID_SIZE/2 - 8)
        return
    end
    
    if theme == "fire" then
        local gradient = math.sin(love.timer.getTime() * 5) * 0.2 + 0.5
        love.graphics.setColor(0.8, 0.3 + gradient, 0, 1)
        love.graphics.rectangle("fill", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        love.graphics.setColor(1, 0.5, 0, 1)
        love.graphics.rectangle("line", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        
    elseif theme == "water" then
        local wave = math.sin(love.timer.getTime() * 3 + px * 0.1) * 0.2 + 0.5
        love.graphics.setColor(0, 0.3 + wave, 0.8, 1)
        love.graphics.rectangle("fill", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        love.graphics.setColor(0, 0.6, 1, 1)
        love.graphics.rectangle("line", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        
    elseif theme == "forest" then
        love.graphics.setColor(0.2, 0.6, 0.2, 1)
        love.graphics.rectangle("fill", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        love.graphics.setColor(0.3, 0.8, 0.3, 1)
        love.graphics.rectangle("line", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        
    elseif theme == "electric" then
        local flicker = math.floor(love.timer.getTime() * 10) % 2
        love.graphics.setColor(0.6, 0.2, 0.8, 1)
        love.graphics.rectangle("fill", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        if flicker == 0 then
            love.graphics.setColor(1, 1, 0, 1)
        else
            love.graphics.setColor(0.8, 0.2, 1, 1)
        end
        love.graphics.rectangle("line", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        
    elseif theme == "crystal" then
        local pulse = math.sin(love.timer.getTime() * 4) * 0.3 + 0.5
        love.graphics.setColor(0.2, 0.5 + pulse, 0.8, 1)
        love.graphics.rectangle("fill", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        love.graphics.setColor(0.8, 0.4, 1, 1)
        love.graphics.rectangle("line", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        
    else
        love.graphics.setColor(0, 0, 0.6, 1)
        love.graphics.rectangle("fill", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
        love.graphics.setColor(0, 0, 0.8, 1)
        love.graphics.rectangle("line", px, py, GRID_SIZE - 1, GRID_SIZE - 1)
    end
end

-- Desenhar pontos
function Maze:drawDot(px, py, theme)
    local centerX = px + GRID_SIZE/2
    local centerY = py + GRID_SIZE/2
    local pulse = math.sin(love.timer.getTime() * 5) * 0.3 + 0.7
    
    if theme == "fire" then
        love.graphics.setColor(1, 0.3 + pulse*0.3, 0, 1)
    elseif theme == "water" then
        love.graphics.setColor(0.2, 0.5 + pulse*0.3, 1, 1)
    elseif theme == "forest" then
        love.graphics.setColor(0.3, 0.9, 0.2, 1)
    elseif theme == "electric" then
        love.graphics.setColor(1, 0.8 + pulse*0.2, 0, 1)
    elseif theme == "crystal" then
        love.graphics.setColor(0.5, 0.8, 1, 1)
    else
        love.graphics.setColor(1, 0.9, 0.4, 1)
    end
    
    love.graphics.circle("fill", centerX, centerY, 3)
end

-- Desenhar power pellets
function Maze:drawPowerPellet(px, py, theme)
    local centerX = px + GRID_SIZE/2
    local centerY = py + GRID_SIZE/2
    local pulse = math.sin(love.timer.getTime() * 8) * 0.3 + 0.7
    
    if theme == "fire" then
        love.graphics.setColor(1, 0.2, 0, 1)
        love.graphics.circle("fill", centerX, centerY, 14)
        love.graphics.setColor(1, 0.5, 0, 1)
        love.graphics.circle("fill", centerX, centerY, 10)
        love.graphics.setColor(1, 0.8, 0, 1)
        love.graphics.circle("fill", centerX, centerY, 6)
        
    elseif theme == "water" then
        love.graphics.setColor(0, 0.3, 1, 1)
        love.graphics.circle("fill", centerX, centerY, 14)
        love.graphics.setColor(0.3, 0.6, 1, 1)
        love.graphics.circle("fill", centerX, centerY, 10)
        love.graphics.setColor(0.6, 0.8, 1, 1)
        love.graphics.circle("fill", centerX, centerY, 6)
        
    elseif theme == "forest" then
        love.graphics.setColor(0, 0.6, 0, 1)
        love.graphics.circle("fill", centerX, centerY, 14)
        love.graphics.setColor(0.3, 0.9, 0.2, 1)
        love.graphics.circle("fill", centerX, centerY, 10)
        love.graphics.setColor(0.6, 1, 0.4, 1)
        love.graphics.circle("fill", centerX, centerY, 6)
        
    elseif theme == "electric" then
        local flicker = math.floor(love.timer.getTime() * 15) % 2
        if flicker == 0 then
            love.graphics.setColor(1, 0, 1, 1)
        else
            love.graphics.setColor(1, 1, 0, 1)
        end
        love.graphics.circle("fill", centerX, centerY, 14)
        
    else
        love.graphics.setColor(0.8, 0.2, 0.8, 1)
        love.graphics.circle("fill", centerX, centerY, 14)
        love.graphics.setColor(1, 0.4, 1, 1)
        love.graphics.circle("fill", centerX, centerY, 10)
        love.graphics.setColor(1, 0.8, 1, 1)
        love.graphics.circle("fill", centerX, centerY, 6)
    end
end

-- Desenhar zonas de bônus
function Maze:drawBonusZones()
    for _, zone in ipairs(self.bonusZones) do
        if not zone.collected then
            local px = (zone.x - 1) * GRID_SIZE
            local py = (zone.y - 1) * GRID_SIZE
            local centerX = px + GRID_SIZE/2
            local centerY = py + GRID_SIZE/2
            local pulse = math.sin(love.timer.getTime() * 6) * 0.3 + 0.7
            
            -- Efeito de estrela pulsante
            love.graphics.setColor(zone.color[1], zone.color[2], zone.color[3], pulse)
            love.graphics.circle("fill", centerX, centerY, 12)
            
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.setFont(love.graphics.newFont(14))
            love.graphics.print("⭐", centerX - 5, centerY - 7)
            
            love.graphics.setFont(love.graphics.newFont(10))
            love.graphics.setColor(1, 1, 0, 1)
            love.graphics.print(zone.points, centerX - 8, centerY + 5)
        end
    end
end

-- Desenhar itens especiais
function Maze:drawSpecialItems()
    for _, item in ipairs(self.specialItems) do
        if item.active then
            local px = (item.x - 1) * GRID_SIZE
            local py = (item.y - 1) * GRID_SIZE
            local centerX = px + GRID_SIZE/2
            local centerY = py + GRID_SIZE/2
            local pulse = math.sin(love.timer.getTime() * 8) * 0.3 + 0.7
            local bounce = math.sin(love.timer.getTime() * 5) * 3
            
            if item.sprite then
                love.graphics.setColor(1, 1, 1, pulse)
                love.graphics.draw(item.sprite, centerX - 12, centerY - 12 + bounce, 0, 0.5, 0.5)
            else
                -- Fallback: desenho geométrico
                love.graphics.setColor(item.color[1], item.color[2], item.color[3], pulse)
                love.graphics.circle("fill", centerX, centerY + bounce, 10)
                love.graphics.setColor(0, 0, 0, 0.5)
                love.graphics.circle("fill", centerX - 3, centerY - 2 + bounce, 2)
                love.graphics.circle("fill", centerX + 3, centerY - 2 + bounce, 2)
            end
            
            -- Mostrar valor
            love.graphics.setFont(love.graphics.newFont(10))
            love.graphics.setColor(1, 1, 0, 1)
            love.graphics.print(item.points, centerX - 6, centerY + 12 + bounce)
        end
    end
end

-- Decorações temáticas
function Maze:drawThemeDecorations()
    -- Área de Fogo (chamas)
    for y = 3, 5 do
        for x = 2, 18, 4 do
            if self.layout[y][x] == 0 then
                local px = (x - 1) * GRID_SIZE
                local py = (y - 1) * GRID_SIZE
                local flame = math.sin(love.timer.getTime() * 10 + x) * 5
                love.graphics.setColor(1, 0.5, 0, 0.3)
                love.graphics.circle("fill", px + GRID_SIZE/2, py + GRID_SIZE/2 - flame, 8)
            end
        end
    end
    
    -- Área de Água (bolhas)
    for y = 6, 7 do
        for x = 2, 18, 3 do
            local bubble = math.sin(love.timer.getTime() * 8 + x * y) * 0.5 + 0.5
            if bubble > 0.8 then
                local px = (x - 1) * GRID_SIZE
                local py = (y - 1) * GRID_SIZE
                love.graphics.setColor(0.5, 0.7, 1, 0.4)
                love.graphics.circle("fill", px + GRID_SIZE/2, py + GRID_SIZE/2, 4)
            end
        end
    end
    
    -- Túneis (efeito especial)
    for _, tunnel in ipairs(self.tunnels) do
        local px = (tunnel.x - 1) * GRID_SIZE
        local py = (tunnel.y - 1) * GRID_SIZE
        local centerX = px + GRID_SIZE/2
        local centerY = py + GRID_SIZE/2
        local pulse = math.sin(love.timer.getTime() * 4) * 0.3 + 0.5
        
        love.graphics.setColor(0.5, 0, 0.5, pulse)
        love.graphics.circle("fill", centerX, centerY, 15)
        love.graphics.setColor(0.8, 0.2, 0.8, pulse)
        love.graphics.circle("fill", centerX, centerY, 10)
        love.graphics.setColor(1, 0.5, 1, 1)
        love.graphics.print("🌀", centerX - 6, centerY - 7)
    end
end

return Maze