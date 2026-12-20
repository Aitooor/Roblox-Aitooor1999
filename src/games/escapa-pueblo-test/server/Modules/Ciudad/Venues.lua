local V, C = Vector3.new, CFrame.new
local neon = Enum.Material.Neon
local signs = { "CINE AURORA", "MERCADO DE NIEVE", "TALLER 67", "METRO • LÍNEA 67" }
local colors = { "c173ff", "54ffb2", "ff9738", "4bdfff" }
return function(city, blocks, part, sign, lamp, center, tile)
    local base = C(center) * CFrame.Angles(0, tile.turn * math.pi / 2, 0)
    local kind = tile.kind
    local color = colors[kind]
    local function piece(name, x, y, z, w, h, d, tint, material, solid)
        local cf = base * C(x, y, z)
        local p = part(if solid then blocks else city, name, cf.Position, V(w, h, d), tint, material, solid)
        p.CFrame = cf
        return p
    end
    local roof = piece("Nieve", 0, 24, 0, 45, 1, 45, "e3ecff", Enum.Material.Snow)
    roof.CastShadow = false
    for _, s in { -1, 1 } do
        local face = if s == -1 then Enum.NormalId.Front else Enum.NormalId.Back
        local title = piece("Marquesina", 0, 20, s * 22, 40, 6, 1, "15172c")
        sign(title, signs[kind], face)
        for i = -4, 4 do
            piece("Bombilla", 4 * i, 16.5, s * 22, 1, 1, 1, color, neon)
        end
        for _, t in { -1, 1 } do
            piece("Pilar", s * 20, 12, t * 20, 2, 24, 2, "47506a", nil, true)
            piece("Franja", s * 20, 10, t * 21.1, 1, 17, 0.2, color, neon)
        end
        piece("Flecha", s * 6, 0.15, 0, 0.35, 0.1, 42, color, neon)
        if kind == 1 then
            for j = 0, 3 do
                piece("Butacas", s * 14, 1.3, 9 - j * 6, 9, 2.6, 3, "942450", nil, true)
                piece("Respaldo", s * 14, 2.8, 10 - j * 6, 9, 2, 1, "e44370")
            end
            local poster = piece("Cartel", s * 14, 8, -17, 12, 8, 1, "260f36")
            sign(poster, "PAN Y FURIA 67", Enum.NormalId.Back)
        elseif kind == 2 then
            for j = -1, 1 do
                piece("Puesto", s * 15, 2, j * 13, 10, 4, 9, "885743", nil, true)
                for k = -2, 2 do
                    piece("Toldo", s * 15 + k * 2, 9, j * 13, 2, 1, 10, if k % 2 == 0 then color else "fff2d6")
                    piece("Fruta", s * 15 + k * 1.6, 4.6, j * 13, 1.6, 1.6, 1.6, if j == 0 then "f1b622" else "df4736").Shape =
                        Enum.PartType.Ball
                end
            end
        elseif kind == 3 then
            piece("Elevador", s * 10, 8, 0, 2, 16, 6, color, nil, true)
            piece("Caja", s * 16, 3, 14, 7, 6, 6, "a73325", nil, true)
            for j = 1, 3 do
                piece("Cajon", s * 16, j * 1.5, 10.9, 5, 0.2, 0.2, "cbdeeb")
            end
            for _, t in { -1, 1 } do
                piece("Rueda", s * 5, 15, t * 7, 2, 4, 4, "14131e").Shape = Enum.PartType.Cylinder
            end
        else
            for j = -1, 1 do
                piece("Vagon", s * 10, 6, j * 14, 1, 12, 8, "376693", nil, true)
                piece("Ventana", s * 10, 7, j * 14, 1.2, 5, 6, color, neon)
                piece("Banco", s * 8, 1.5, j * 14, 3, 3, 8, "30415f", nil, true)
            end
            piece("Raíl", s * 4, 0.15, 0, 0.5, 0.2, 42, "95aab4")
        end
    end
    if kind == 3 then
        piece("Camioneta", 0, 16, 0, 12, 4, 21, "d88e37")
        piece("Cabina", 0, 20, -4, 11, 4, 8, "395667")
    elseif kind == 1 then
        piece("Pantalla", -21, 9, 0, 0.5, 11, 24, "e3c2ff", neon)
    end
    local light = piece("Interior", 0, 12, 0, 4, 0.4, 4, color, neon)
    lamp(light, 27, 2)
    return { center = center, base = base, light = light, kind = kind }
end
