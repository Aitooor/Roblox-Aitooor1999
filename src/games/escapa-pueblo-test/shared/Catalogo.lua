-- Preserve v29 commerce in the original universe only. Studio and Pueblo DEV always simulate.
local products = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Productos")
)
local pass = 2130412238
local entorno = "Produccion" -- Prueba, Cerrado o Produccion
local studio = game:GetService("RunService"):IsStudio()
local propio = game.GameId == 10790258069 and game.PlaceId == 90894382439911
local prueba = game.GameId == 10791055759 and game.PlaceId == 78512411467281
local valid = pass > 0
local ids = {}
for _, item in products do
    if item.id <= 0 or ids[item.id] then
        valid = false
    end
    ids[item.id] = true
end
local modos = {
    Ceredy = {
        fases = {},
        equipo = {},
        premios = {
            Duelo = { monedas = 10, xp = 15 },
            Campeon = { monedas = 35, xp = 40 },
            Finalista = { monedas = 5, xp = 10 },
        },
    },
    PuertaRoja = {
        fases = { Casa = true, Noche = true },
        equipo = { Continuacion = true, Luz = true, Luna = true },
        premios = {
            Llave = { monedas = 2, xp = 5 },
            Fusible = { monedas = 5, xp = 6 },
            Retrato = { monedas = 5, xp = 6 },
            Cajon = { monedas = 3, max = 8, xp = 2 },
            Moneda = { monedas = 1, xp = 1 },
            Escape = { monedas = 12, xp = 20, giros = 1, escape = true },
        },
    },
    Ciudad = {
        fases = {},
        equipo = {},
        premios = {
            Generador = { monedas = 4, xp = 8 },
            Sello = { monedas = 5, xp = 8 },
            PanDorado = { monedas = 5, xp = 8 },
            Esquive = { monedas = 2, xp = 4 },
            Escape = { monedas = 18, xp = 30, giros = 1, escape = true },
            RangoS = { monedas = 15, xp = 25, giros = 1 },
        },
    },
}
local function permite(state, key, enPlaza)
    local modo = modos[state:GetAttribute("Modo")]
    local fase = state:GetAttribute("Fase")
    return modo ~= nil
        and modo.equipo[key] == true
        and ((enPlaza == true and fase == "Plaza") or modo.fases[fase] == true)
end
return {
    modos = modos,
    permite = permite,
    simulacion = studio or prueba or (propio and entorno == "Prueba"),
    ventas = propio and not studio and valid and entorno == "Produccion",
    pasePrueba = 399,
    paseId = pass,
    trajes = { [1] = 900, [2] = 1500, [3] = 2400, [4] = 3600, [6] = 4800, [7] = 6500, [8] = 7500, [9] = 9500 },
    giro = 50,
    abono = 60,
    items = {
        { id = "Zorro", name = "Huevo • Zorro de fuego", price = 450, slot = "Pet" },
        { id = "Buho", name = "Huevo • Búho astral", price = 750, slot = "Pet" },
        { id = "Alas", name = "Cofre • Alas de hielo", price = 1200, slot = "Espalda" },
        { id = "Alfombra", name = "Alfombra voladora", slot = "Vuelo" },
        { id = "Corona", name = "Corona del invierno", slot = "Cabeza" },
        { id = "Rey", name = "Rey polar", slot = "Pet" },
    },
    niveles = { 0, 60, 130, 250 },
    badges = { PrimerEscape = 0, Racha3 = 0, RangoSCiudad = 0 },
}
