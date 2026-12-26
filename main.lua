-- name: TreeCapitator
-- id: treecapitator
-- version: 1.0.0
-- permissions: commands

local quebrando = false

local function ehMadeira(id)
    if not id then return false end
    -- Verifica se o bloco é qualquer tronco (log) ou caule do Nether (stem)
    return string.find(id, "_log") ~= nil or string.find(id, "_stem") ~= nil
end

local function derrubarArvore(startX, startY, startZ)
    local fila = {{x = startX, y = startY, z = startZ}}
    local visitados = {}
    local limite = 120 -- Limite de blocos para não travar o jogo em florestas gigantes
    local cont = 0

    visitados[startX .. "," .. startY .. "," .. startZ] = true

    while #fila > 0 and cont < limite do
        local atual = table.remove(fila, 1)

        -- Quebra o bloco (exceto o primeiro que você já quebrou na mão)
        if not (atual.x == startX and atual.y == startY and atual.z == startZ) then
            commands.run(string.format("setblock %d %d %d air destroy", atual.x, atual.y, atual.z))
            cont = cont + 1
        end

        -- Procura troncos vizinhos em todas as direções (incluindo diagonais)
        for dx = -1, 1 do
            for dy = 0, 1 do -- Olha para os lados e para cima
                for dz = -1, 1 do
                    local nx, ny, nz = atual.x + dx, atual.y + dy, atual.z + dz
                    local chave = nx .. "," .. ny .. "," .. nz

                    if not visitados[chave] then
                        visitados[chave] = true
                        local blocoVizinho = world.block(nx, ny, nz)
                        if ehMadeira(blocoVizinho) then
                            table.insert(fila, {x = nx, y = ny, z = nz})
                        end
                    end
                end
            end
        end
    end
end

events.on("block_break", function(e)
    if quebrando then return end
    if ehMadeira(e.block) then
        quebrando = true
        derrubarArvore(e.x, e.y, e.z)
        quebrando = false
    end
end)
