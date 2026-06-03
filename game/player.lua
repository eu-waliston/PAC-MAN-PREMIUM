-- ============================================
-- JOGADOR (PAC-MAN)
-- ============================================

local Player = {}
Player.__index = Player

function Player:new(maze)
    local p = {
        gridX = 9, gridY = 13,
        realX = 0, realY = 0,
        direction = "right",
        nextDirection = "right",
        lives = 3,
        score = 0,
        invincible = false,
        invincibleTimer = 0,
        animationFrame = 1,
        animationTimer = 0,
        maze = maze,
        sprites = {
            right = {},
            left = {},
            up = {},
            down = {}
        }
    }
    setmetatable(p, Player)
    p.realX, p.realY = gridToPixel(p.gridX, p.gridY)
    return p
end

function Player:loadSprites()
    local loaded = false
    local directions = {"right", "left", "up", "down"}
    
    for _, dir in ipairs(directions) do
        for frame = 1, 3 do
            local filename1 = "sprites/" .. dir .. "_" .. frame .. ".png"
            local filename2 = "sprites/" .. dir .. "_" .. frame .. "2.png"
            
            local img = nil
            if love.filesystem.getInfo(filename1) then
                img = love.graphics.newImage(filename1)
            elseif love.filesystem.getInfo(filename2) then
                img = love.graphics.newImage(filename2)
            end
            
            if img then
                table.insert(self.sprites[dir], img)
                loaded = true
            end
        end
    end
    
    if loaded then
        print("✅ Sprites do Pac-Man carregados")
        for _, dir in ipairs(directions) do
            print("   " .. dir .. ": " .. #self.sprites[dir] .. " frames")
        end
    else
        print("⚠️ Usando desenho geométrico como fallback")
    end
    
    return loaded
end

function Player:tryChangeDirection()
    if self.maze:canMove(self.gridX, self.gridY, self.nextDirection) then
        self.direction = self.nextDirection
    end
end

function Player:update(dt, onEat, onPowerUp)
    self:tryChangeDirection()
    
    local cellCenterX, cellCenterY = gridToPixel(self.gridX, self.gridY)
    local dx = cellCenterX - self.realX
    local dy = cellCenterY - self.realY
    local distanceToCenter = math.sqrt(dx*dx + dy*dy)
    
    if distanceToCenter < 1 then
        self.realX = cellCenterX
        self.realY = cellCenterY
        self:tryChangeDirection()
        
        -- Animação
        self.animationTimer = self.animationTimer + dt
        if self.animationTimer > 0.12 then
            self.animationTimer = 0
            self.animationFrame = self.animationFrame + 1
            if self.animationFrame > 3 then
                self.animationFrame = 1
            end
        end
        
        -- Comer ponto
        local eatResult = self.maze:eatDot(self.gridX, self.gridY, function(points)
            self.score = self.score + points
            if onEat then onEat() end
        end)
        
        if eatResult == "power" and onPowerUp then
            onPowerUp()
        end
        
        if self.maze:canMove(self.gridX, self.gridY, self.direction) then
            if self.direction == "right" then self.gridX = self.gridX + 1
            elseif self.direction == "left" then self.gridX = self.gridX - 1
            elseif self.direction == "down" then self.gridY = self.gridY + 1
            elseif self.direction == "up" then self.gridY = self.gridY - 1
            end
        end
    else
        local step = PLAYER_SPEED * dt
        if distanceToCenter < step then
            self.realX = cellCenterX
            self.realY = cellCenterY
        else
            self.realX = self.realX + (dx / distanceToCenter) * step
            self.realY = self.realY + (dy / distanceToCenter) * step
        end
    end
    
    -- Atualizar invencibilidade
    if self.invincible then
        self.invincibleTimer = self.invincibleTimer - dt
        if self.invincibleTimer <= 0 then
            self.invincible = false
        end
    end
end

function Player:reset()
    self.gridX = 9
    self.gridY = 13
    self.realX, self.realY = gridToPixel(self.gridX, self.gridY)
    self.direction = "right"
    self.nextDirection = "right"
    self.lives = 3
    self.score = 0
    self.invincible = false
    self.invincibleTimer = 0
    self.animationFrame = 1
    self.animationTimer = 0
end

function Player:setDirection(key)
    if key == "right" or key == "d" then
        self.nextDirection = "right"
    elseif key == "left" or key == "a" then
        self.nextDirection = "left"
    elseif key == "down" or key == "s" then
        self.nextDirection = "down"
    elseif key == "up" or key == "w" then
        self.nextDirection = "up"
    end
end

function Player:draw()
    local hasSprites = self.sprites[self.direction] and #self.sprites[self.direction] > 0
    
    if hasSprites then
        local frame = self.animationFrame
        local maxFrames = #self.sprites[self.direction]
        if frame < 1 then frame = 1 end
        if frame > maxFrames then frame = maxFrames end
        
        local sprite = self.sprites[self.direction][frame]
        if sprite then
            local sw, sh = sprite:getDimensions()
            local scale = GRID_SIZE / sw
            
            love.graphics.setBlendMode("alpha", "premultiplied")
            love.graphics.setColor(1, 0.9, 0, 1)
            love.graphics.draw(sprite, 
                self.realX - GRID_SIZE/2, 
                self.realY - GRID_SIZE/2,
                0, scale, scale)
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.setBlendMode("alpha")
            return
        end
    end
    
    self:drawFallback()
end

function Player:drawFallback()
    local cx = self.realX
    local cy = self.realY
    local radius = GRID_SIZE/2 - 3
    local mouthAngle = math.pi/4 + math.sin(love.timer.getTime() * 10) * math.pi/6
    
    love.graphics.setColor(1, 0.9, 0, 1)
    
    local startAngle, endAngle
    if self.direction == "right" then
        startAngle = -mouthAngle/2
        endAngle = mouthAngle/2
    elseif self.direction == "left" then
        startAngle = math.pi - mouthAngle/2
        endAngle = math.pi + mouthAngle/2
    elseif self.direction == "down" then
        startAngle = math.pi/2 - mouthAngle/2
        endAngle = math.pi/2 + mouthAngle/2
    else -- up
        startAngle = -math.pi/2 - mouthAngle/2
        endAngle = -math.pi/2 + mouthAngle/2
    end
    
    love.graphics.arc("fill", "pie", cx, cy, radius, startAngle, endAngle)
    
    love.graphics.setColor(0, 0, 0, 1)
    local eyeX, eyeY = cx, cy
    if self.direction == "right" then
        eyeX = cx + radius * 0.3
        eyeY = cy - radius * 0.2
    elseif self.direction == "left" then
        eyeX = cx - radius * 0.3
        eyeY = cy - radius * 0.2
    elseif self.direction == "down" then
        eyeX = cx
        eyeY = cy + radius * 0.2
    else
        eyeX = cx
        eyeY = cy - radius * 0.4
    end
    love.graphics.circle("fill", eyeX, eyeY, radius * 0.15)
end

return Player