--!strict
-- Game catalog for Casa 2 (Puerta Violeta — Juegos de Ceredy).
-- Inspired by the rules in the reference video: player picks, Ceredy plays fair, no repeats.

local CeredyGames = {}

CeredyGames.TARGET_ROUNDS = 7
CeredyGames.LOBBY_SECONDS = 12
CeredyGames.PICK_SECONDS = 10
CeredyGames.RESULT_SECONDS = 3
CeredyGames.RANKING_SECONDS = 9

export type GameDef = {
    id: string,
    title: string,
    short: string,
    color: string,
    duration: number,
    desc: string,
}

CeredyGames.LIST = {
    {
        id = "rps",
        title = "Piedra, Papel o Tijera",
        short = "DUELO",
        color = "8b3dff",
        duration = 14,
        desc = "Ceredy descarta una jugada. Usá la pista para ganar o empatar.",
    },
    {
        id = "blink",
        title = "No Parpadees",
        short = "MIRADA",
        color = "ff4f7a",
        duration = 14,
        desc = "Tocá una vez por luz verde. Tres aciertos. El rojo te elimina.",
    },
    {
        id = "dice",
        title = "Dados del Pueblo",
        short = "AZAR",
        color = "ffb830",
        duration = 14,
        desc = "Superá o igualá a Ceredy. Podés volver a tirar el dado menor una vez.",
    },
    {
        id = "riddle",
        title = "Adivinanza",
        short = "MENTE",
        color = "30d6c2",
        duration = 16,
        desc = "Respondé el acertijo del pueblo antes de que termine el tiempo.",
    },
    {
        id = "ttt",
        title = "Ta-Te-Ti",
        short = "TABLERO",
        color = "5d8bff",
        duration = 28,
        desc = "Jugá 3 en línea contra Ceredy. Ganar o empatar te mantiene con vida.",
    },
    {
        id = "race",
        title = "Carrera a la Meta",
        short = "VELOZ",
        color = "ff7e33",
        duration = 14,
        desc = "Alterná los pies. Llegá a 18 pasos antes que la sombra.",
    },
} :: { GameDef }

CeredyGames.BY_ID = {} :: { [string]: GameDef }
CeredyGames.IDS = {} :: { string }
for _, g in ipairs(CeredyGames.LIST) do
    CeredyGames.BY_ID[g.id] = g
    table.insert(CeredyGames.IDS, g.id)
end

CeredyGames.RIDDLES = {
    {
        q = "¿Qué palabra tiene las cinco vocales una sola vez?",
        options = { "MURCIÉLAGO", "ESCORPIÓN", "FERROCARRIL", "MARIPOSA" },
        answer = 1,
    },
    {
        q = "Blanca por dentro, verde por fuera. Si querés que te lo diga, espera.",
        options = { "MANZANA", "PERA", "SANDÍA", "LIMÓN" },
        answer = 2,
    },
    {
        q = "Tiene agujas pero no cose, tiene números pero no cuenta.",
        options = { "BRÚJULA", "RELOJ", "CACTUS", "TECLADO" },
        answer = 2,
    },
    {
        q = "Cuanto más grande es, menos se ve. ¿Qué es?",
        options = { "LA NIEBLA", "EL VIENTO", "LA OSCURIDAD", "EL SILENCIO" },
        answer = 3,
    },
    {
        q = "Siempre corro y nunca camino, tengo cama y nunca duermo.",
        options = { "EL RÍO", "EL TREN", "EL RELOJ", "EL CABALLO" },
        answer = 1,
    },
}

return CeredyGames
