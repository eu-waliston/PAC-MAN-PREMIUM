-- ============================================
-- FUNÇÕES UTILITÁRIAS
-- ============================================

-- Função para converter grid para pixel
function gridToPixel(gridX, gridY)
    return (gridX - 1) * GRID_SIZE + GRID_SIZE/2,
           (gridY - 1) * GRID_SIZE + GRID_SIZE/2
end

-- Contar pontos
function countDots(maze)
    local count = 0
    for y = 1, GRID_HEIGHT do
        for x = 1, GRID_WIDTH do
            if maze[y][x] == 0 or maze[y][x] == 3 then
                count = count + 1
            end
        end
    end
    return count
end