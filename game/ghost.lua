-- ============================================
-- FANTASMAS COM IA AVANÇADA
-- Comportamentos: Perseguição, Emboscada, Aleatório e Patrulha
-- ============================================

local Ghost = {}
Ghost.__index = Ghost

-- Função auxiliar para copiar tabela de cores
local function copyColor(color)
    return {color[1], color[2], color[3], color[4]}
end

function Ghost:new(x, y, color, name, maze)
    local g = {
        gridX = x, gridY = y,
        realX = 0, realY = 0,
        direction = "right",
        color = copyColor(color),
        normalColor = copyColor(color),
        scared = false,
        scaredTimer = 0,
        name = name,
        maze = maze,
        -- Novas propriedades para IA
        behavior = nil,  -- chase, ambush, random, patrol
        targetX = 0, targetY = 0,
        patrolPoints = {},
        currentPatrolIndex = 1,
        decisionTimer = 0,
        lastPlayerX = 0,
        lastPlayerY = 0
    }
    setmetatable(g, Ghost)
    g.realX, g.realY = gridToPixel(g.gridX, g.gridY)
    
    -- Configurar comportamento baseado no nome
    if name == "Blinky" then
        g.behavior = "chase"  -- Perseguidor agressivo
    elseif name == "Pinky" then
        g.behavior = "ambush"  -- Emboscada (vai na frente do jogador)
    elseif name == "Inky" then
        g.behavior = "random"  -- Aleatório imprevisível
    elseif name == "Clyde" then
        g.behavior = "patrol"  -- Patrulha áreas específicas
        g:setupPatrolPoints()
    end
    
    return g
end

-- Configurar pontos de patrulha para o Clyde
function Ghost:setupPatrolPoints()
    self.patrolPoints = {
        {x = 5, y = 5}, {x = 15, y = 5},
        {x = 15, y = 11}, {x = 5, y = 11},
        {x = 10, y = 8}  -- Centro
    }
end

-- Calcular distância entre dois pontos
function Ghost:getDistance(x1, y1, x2, y2)
    return math.abs(x1 - x2) + math.abs(y1 - y2)  -- Manhattan distance
end

-- Encontrar melhor direção baseado no alvo
function Ghost:findBestDirection(targetX, targetY)
    local directions = {"up", "down", "left", "right"}
    local bestDir = nil
    local bestDist = math.huge
    
    for _, dir in ipairs(directions) do
        if self.maze:canMove(self.gridX, self.gridY, dir) then
            local newX, newY = self.gridX, self.gridY
            if dir == "right" then newX = self.gridX + 1
            elseif dir == "left" then newX = self.gridX - 1
            elseif dir == "down" then newY = self.gridY + 1
            elseif dir == "up" then newY = self.gridY - 1
            end
            
            -- Não voltar na direção oposta
            if (dir == "right" and self.direction ~= "left") or
               (dir == "left" and self.direction ~= "right") or
               (dir == "down" and self.direction ~= "up") or
               (dir == "up" and self.direction ~= "down") then
                
                local dist = self:getDistance(newX, newY, targetX, targetY)
                if dist < bestDist then
                    bestDist = dist
                    bestDir = dir
                end
            end
        end
    end
    
    return bestDir
end

-- Comportamento de Perseguição (Blinky)
function Ghost:chaseBehavior(player)
    -- Persegue diretamente o jogador
    local targetX = player.gridX
    local targetY = player.gridY
    
    -- Fica mais agressivo quando poucos dots restam
    if self.maze.dotsRemaining < 50 then
        -- Fica mais rápido e mais agressivo
        self.aggressive = true
    end
    
    return self:findBestDirection(targetX, targetY)
end

-- Comportamento de Emboscada (Pinky)
function Ghost:ambushBehavior(player, playerDirection)
    -- Tenta prever a movimentação do jogador
    local targetX = player.gridX
    local targetY = player.gridY
    
    -- Vai 4 células à frente na direção do jogador
    if playerDirection == "right" then
        targetX = targetX + 4
    elseif playerDirection == "left" then
        targetX = targetX - 4
    elseif playerDirection == "down" then
        targetY = targetY + 4
    elseif playerDirection == "up" then
        targetY = targetY - 4
    end
    
    return self:findBestDirection(targetX, targetY)
end

-- Comportamento Aleatório (Inky)
function Ghost:randomBehavior()
    -- Movimento aleatório mas evitando ficar preso
    local directions = {"up", "down", "left", "right"}
    local validDirs = {}
    
    for _, dir in ipairs(directions) do
        if self.maze:canMove(self.gridX, self.gridY, dir) then
            if (dir == "right" and self.direction ~= "left") or
               (dir == "left" and self.direction ~= "right") or
               (dir == "down" and self.direction ~= "up") or
               (dir == "up" and self.direction ~= "down") then
                table.insert(validDirs, dir)
            end
        end
    end
    
    if #validDirs > 0 then
        -- Inky é mais imprevisível - muda de direção mais frequentemente
        if math.random() < 0.3 then  -- 30% de chance de mudar
            return validDirs[math.random(#validDirs)]
        end
    end
    
    return nil
end

-- Comportamento de Patrulha (Clyde)
function Ghost:patrolBehavior(player)
    -- Alterna entre patrulha e perseguição baseado na distância
    local distToPlayer = self:getDistance(self.gridX, self.gridY, player.gridX, player.gridY)
    
    -- Se estiver longe, faz patrulha
    if distToPlayer > 8 then
        -- Ir para próximo ponto de patrulha
        local target = self.patrolPoints[self.currentPatrolIndex]
        
        -- Se chegou perto do ponto, muda para o próximo
        if self:getDistance(self.gridX, self.gridY, target.x, target.y) < 2 then
            self.currentPatrolIndex = self.currentPatrolIndex + 1
            if self.currentPatrolIndex > #self.patrolPoints then
                self.currentPatrolIndex = 1
            end
            target = self.patrolPoints[self.currentPatrolIndex]
        end
        
        return self:findBestDirection(target.x, target.y)
    else
        -- Se estiver perto, persegue
        return self:findBestDirection(player.gridX, player.gridY)
    end
end

-- Comportamento quando assustado
function Ghost:scaredBehavior()
    -- Foge do jogador
    local directions = {"up", "down", "left", "right"}
    local bestDir = nil
    local bestDist = -math.huge  -- Queremos a maior distância
    
    -- Tentar encontrar um ponto seguro (canto do mapa)
    local safeX, safeY = 1, 1
    if self.gridX > 10 then safeX = GRID_WIDTH end
    if self.gridY > 8 then safeY = GRID_HEIGHT end
    
    for _, dir in ipairs(directions) do
        if self.maze:canMove(self.gridX, self.gridY, dir) then
            local newX, newY = self.gridX, self.gridY
            if dir == "right" then newX = self.gridX + 1
            elseif dir == "left" then newX = self.gridX - 1
            elseif dir == "down" then newY = self.gridY + 1
            elseif dir == "up" then newY = self.gridY - 1
            end
            
            -- Evitar voltar na direção oposta
            if (dir == "right" and self.direction ~= "left") or
               (dir == "left" and self.direction ~= "right") or
               (dir == "down" and self.direction ~= "up") or
               (dir == "up" and self.direction ~= "down") then
                
                local dist = self:getDistance(newX, newY, safeX, safeY)
                if dist > bestDist then
                    bestDist = dist
                    bestDir = dir
                end
            end
        end
    end
    
    return bestDir
end

-- Decidir próximo movimento baseado no comportamento
function Ghost:decideDirection(player, playerDirection)
    if self.scared then
        return self:scaredBehavior()
    end
    
    if self.behavior == "chase" then
        return self:chaseBehavior(player)
    elseif self.behavior == "ambush" then
        return self:ambushBehavior(player, playerDirection)
    elseif self.behavior == "random" then
        return self:randomBehavior()
    elseif self.behavior == "patrol" then
        return self:patrolBehavior(player)
    end
    
    return nil
end

function Ghost:update(dt, player, playerDirection)
    local cellCenterX, cellCenterY = gridToPixel(self.gridX, self.gridY)
    local dx = cellCenterX - self.realX
    local dy = cellCenterY - self.realY
    local distanceToCenter = math.sqrt(dx*dx + dy*dy)
    
    if distanceToCenter < 1 then
        self.realX = cellCenterX
        self.realY = cellCenterY
        
        -- Tomar decisão a cada 0.3 segundos (menos processamento)
        self.decisionTimer = self.decisionTimer - dt
        if self.decisionTimer <= 0 then
            self.decisionTimer = 0.3
            
            local newDirection = self:decideDirection(player, playerDirection)
            if newDirection then
                self.direction = newDirection
            end
        end
        
        -- Salvar última posição do jogador
        self.lastPlayerX = player.gridX
        self.lastPlayerY = player.gridY
        
        if self.maze:canMove(self.gridX, self.gridY, self.direction) then
            if self.direction == "right" then self.gridX = self.gridX + 1
            elseif self.direction == "left" then self.gridX = self.gridX - 1
            elseif self.direction == "down" then self.gridY = self.gridY + 1
            elseif self.direction == "up" then self.gridY = self.gridY - 1
            end
        end
    else
        -- Velocidade base (fantasmas mais lentos quando assustados)
        local speed = GHOST_SPEED
        if self.scared then 
            speed = 120
            -- Adicionar efeito de tremor quando assustado
            local shake = math.sin(love.timer.getTime() * 30) * 2
            self.realX = self.realX + shake * 0.5
        end
        
        -- Acelerar quando em modo agressivo (poucos dots)
        if self.aggressive and not self.scared then
            speed = speed * 1.2
        end
        
        local step = speed * dt
        if distanceToCenter < step then
            self.realX = cellCenterX
            self.realY = cellCenterY
        else
            self.realX = self.realX + (dx / distanceToCenter) * step
            self.realY = self.realY + (dy / distanceToCenter) * step
        end
    end
    
    -- Atualizar modo assustado
    if self.scared then
        self.scaredTimer = self.scaredTimer - dt
        if self.scaredTimer <= 0 then
            self.scared = false
            self.color = copyColor(self.normalColor)
            self.aggressive = false
        end
    end
end

function Ghost:setScared(duration)
    self.scared = true
    self.scaredTimer = duration
    self.color = {0.3, 0.3, 1, 1}
end

function Ghost:reset()
    -- Posições iniciais diferentes para cada fantasma
    if self.name == "Blinky" then
        self.gridX = 9; self.gridY = 7
        self.direction = "right"
        self.behavior = "chase"
    elseif self.name == "Clyde" then
        self.gridX = 9; self.gridY = 8
        self.direction = "left"
        self.behavior = "patrol"
        self.currentPatrolIndex = 1
    elseif self.name == "Inky" then
        self.gridX = 8; self.gridY = 7
        self.direction = "down"
        self.behavior = "random"
    elseif self.name == "Pinky" then
        self.gridX = 10; self.gridY = 7
        self.direction = "up"
        self.behavior = "ambush"
    end
    
    self.realX, self.realY = gridToPixel(self.gridX, self.gridY)
    self.scared = false
    self.scaredTimer = 0
    self.color = copyColor(self.normalColor)
    self.aggressive = false
    self.decisionTimer = 0
end

function Ghost:draw()
    local cx = self.realX
    local cy = self.realY
    local radius = GRID_SIZE/2 - 3
    
    if self.scared then
        -- Efeito piscante para fantasmas assustados
        if math.floor(love.timer.getTime() * 10) % 2 == 0 then
            love.graphics.setColor(0.3, 0.3, 1, 1)
        else
            love.graphics.setColor(0.5, 0.5, 1, 1)
        end
    else
        love.graphics.setColor(self.color)
    end
    
    -- Corpo do fantasma
    love.graphics.circle("fill", cx, cy - radius/2, radius)
    love.graphics.rectangle("fill", cx - radius, cy - radius/2, radius * 2, radius)
    
    -- Babados na parte inferior (onda)
    local wave = math.sin(love.timer.getTime() * 15) * 2
    for i = -radius + 4, radius - 4, 8 do
        love.graphics.circle("fill", cx + i, cy + radius/2 + wave, 4)
    end
    
    -- Olhos (brancos)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.circle("fill", cx - radius/2.5, cy - radius/4, radius/3)
    love.graphics.circle("fill", cx + radius/2.5, cy - radius/4, radius/3)
    
    -- Pupilas (pretas) - olhos seguem o jogador
    love.graphics.setColor(0, 0, 0, 1)
    
    -- Direção dos olhos baseada na direção do movimento
    local eyeOffsetX = 0
    local eyeOffsetY = 0
    if self.direction == "right" then
        eyeOffsetX = 2
    elseif self.direction == "left" then
        eyeOffsetX = -2
    elseif self.direction == "down" then
        eyeOffsetY = 2
    elseif self.direction == "up" then
        eyeOffsetY = -2
    end
    
    love.graphics.circle("fill", cx - radius/2.5 + eyeOffsetX, cy - radius/4 + eyeOffsetY, radius/6)
    love.graphics.circle("fill", cx + radius/2.5 + eyeOffsetX, cy - radius/4 + eyeOffsetY, radius/6)
    
    -- Sobrancelhas quando assustado
    if self.scared then
        love.graphics.setColor(0, 0, 0, 1)
        love.graphics.line(cx - radius/1.5, cy - radius/2, cx - radius/3, cy - radius/2.5)
        love.graphics.line(cx + radius/1.5, cy - radius/2, cx + radius/3, cy - radius/2.5)
    end
    
    -- Mostrar ícone de comportamento (opcional, para debug)
    if false then  -- Desativar para não poluir a tela
        love.graphics.setFont(love.graphics.newFont(8))
        if self.behavior == "chase" then
            love.graphics.setColor(1, 0, 0, 0.5)
            love.graphics.print("🏃", cx - 5, cy + radius)
        elseif self.behavior == "ambush" then
            love.graphics.setColor(1, 0.5, 0, 0.5)
            love.graphics.print("🎯", cx - 5, cy + radius)
        elseif self.behavior == "random" then
            love.graphics.setColor(0, 1, 0, 0.5)
            love.graphics.print("🎲", cx - 5, cy + radius)
        elseif self.behavior == "patrol" then
            love.graphics.setColor(0, 0.5, 1, 0.5)
            love.graphics.print("🚶", cx - 5, cy + radius)
        end
    end
end

return Ghost