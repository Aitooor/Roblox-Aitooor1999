local Players = game.Players

local catalog =
    require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Catalogo)
local TagsCatalog =
    require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").TagsCatalog)
local ms = game:GetService("MarketplaceService")
local BadgeService = game:GetService("BadgeService")
local demo = game:GetService("RunService"):IsStudio() or game.GameId == 0
local db = not demo and game:GetService("DataStoreService"):GetDataStore("FeriaInvierno_01")
local key = game.JobId
local sessions = {}
local P = {}
local fwEconomy, fwProgress = nil, nil
local roundState = nil
function P.bindFramework(economy, progress)
    fwEconomy = economy
    fwProgress = progress
end
local fields = {
    "Monedas",
    "XP",
    "Traje1",
    "Traje2",
    "Traje3",
    "Traje4",
    "Traje6",
    "Traje7",
    "Traje8",
    "Traje9",
    "Pet",
    "Vuelo",
    "Espalda",
    "Cabeza",
    "TrajeActivo",
    "TrajeVariante",
    "Giros",
    "Vale1",
    "Vale2",
    "Vale3",
    "Vale4",
    "Zorro",
    "Buho",
    "Alas",
    "EmoteCascabel",
    "EmoteAullido",
    "EmoteHush",
    "Emote67",
    "EmoteSalto",
    "Idioma",
    "MusicaSilenciada",
    "RachaEscapes",
    "DiaLogin",
    "RachaDiaria",
    "CodigosCanjeados",
    "MisionesDia",
    "Mision1",
    "Mision2",
    "Mision3",
    "Mision1Reclamada",
    "Mision2Reclamada",
    "Mision3Reclamada",
    "MisionesNivel",
    "TagsOwned",
    "EstadosOwned",
    "TagActivo",
    "EstadoActivo",
}
local PLAYTIME_TIERS = {
    { secs = 180, monedas = 15, xp = 20, giros = 0 },
    { secs = 480, monedas = 25, xp = 35, giros = 0 },
    { secs = 900, monedas = 40, xp = 50, giros = 1 },
    { secs = 1500, monedas = 65, xp = 80, giros = 1 },
}
local DAILY_REWARDS = {
    { monedas = 15, xp = 20, giros = 0 },
    { monedas = 20, xp = 25, giros = 0 },
    { monedas = 30, xp = 35, giros = 1 },
    { monedas = 35, xp = 40, giros = 0 },
    { monedas = 45, xp = 55, giros = 1 },
    { monedas = 55, xp = 65, giros = 1 },
    { monedas = 80, xp = 100, giros = 3 },
}
local QUEST_TIERS = {
    [1] = {
        { goal = 1, monedas = 25, xp = 30, giros = 0 },
        { goal = 4, monedas = 20, xp = 25, giros = 0 },
        { goal = 60, monedas = 30, xp = 40, giros = 1 },
    },
    [2] = {
        { goal = 3, monedas = 50, xp = 60, giros = 0 },
        { goal = 10, monedas = 45, xp = 55, giros = 0 },
        { goal = 160, monedas = 65, xp = 75, giros = 1 },
    },
    [3] = {
        { goal = 5, monedas = 90, xp = 100, giros = 1 },
        { goal = 20, monedas = 80, xp = 90, giros = 0 },
        { goal = 320, monedas = 110, xp = 120, giros = 2 },
    },
}
local QUEST_TIER_BONUS = {
    [1] = { monedas = 40, xp = 50, giros = 1, msg = "¡Nivel 1 completado! +40 ◆ +1 🎡 • Nivel 2" },
    [2] = { monedas = 80, xp = 90, giros = 2, msg = "¡Nivel 2 completado! +80 ◆ +2 🎡 • Nivel 3 PRO" },
    [3] = { monedas = 120, xp = 150, giros = 2, msg = "¡Misiones PRO completadas! +120 ◆ +2 🎡" },
}
local function questDefsFor(p)
    local lvl = math.clamp(tonumber(p:GetAttribute("MisionesNivel")) or 1, 1, #QUEST_TIERS)
    return QUEST_TIERS[lvl], lvl
end
local CODES = {
    AURA67 = { monedas = 35, xp = 40, giros = 1 },
    SIXSEVEN = { monedas = 25, xp = 30, giros = 1 },
    CIUDAD67 = { monedas = 40, xp = 50, giros = 0 },
}
local ALLOWED_LANGS = {
    ["es-es"] = true,
    ["es-ar"] = true,
    ["es-mx"] = true,
    ["en-us"] = true,
    ["en-gb"] = true,
    ["pt-br"] = true,
    ["pt-pt"] = true,
    fr = true,
    de = true,
    id = true,
    ja = true,
    ko = true,
}
-- Los exclusivos se derivan de la titularidad vigente, nunca del saldo ni del guardado.
local function levels(p)
    if not p:GetAttribute("Pase") then
        return
    end
    local xp = p:GetAttribute("XP") or 0
    for i, item in { "Alfombra", "Rey", "Corona", "Traje5" } do
        if xp >= catalog.niveles[i] then
            p:SetAttribute(item, true)
        end
    end
end
local function celebrate(p)
    local ch = p and p.Character
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "ConfetiPremio"
    emitter.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 221, 89)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 130, 67)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(115, 240, 255)),
    })
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.35),
        NumberSequenceKeypoint.new(0.7, 0.28),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Speed = NumberRange.new(10, 18)
    emitter.Lifetime = NumberRange.new(0.7, 1.2)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.Acceleration = Vector3.new(0, -18, 0)
    emitter.RotSpeed = NumberRange.new(-240, 240)
    emitter.Rate = 0
    emitter.LightEmission = 0.35
    emitter.Parent = root
    emitter:Emit(28)
    task.delay(1.8, function()
        if emitter.Parent then
            emitter:Destroy()
        end
    end)
end
P.celebrate = celebrate
function P.awardBadge(p, badgeKey)
    if not p or demo then
        return false
    end
    local id = catalog.badges and catalog.badges[badgeKey]
    if type(id) ~= "number" or id <= 0 then
        return false
    end
    task.spawn(function()
        pcall(BadgeService.AwardBadge, BadgeService, p.UserId, id)
    end)
    return true
end
local function grantDirect(p, monedas, xp, giros, reason)
    if not p:GetAttribute("Perfil") then
        return false
    end
    monedas = monedas or 0
    xp = xp or 0
    giros = giros or 0
    if monedas ~= 0 then
        p:SetAttribute("Monedas", (p:GetAttribute("Monedas") or 0) + monedas)
        if monedas > 0 then
            p.leaderstats.Ganadas.Value += monedas
        end
        if fwEconomy then
            pcall(fwEconomy.add, p, monedas, reason or "reward")
        end
    end
    if xp ~= 0 then
        p:SetAttribute("XP", (p:GetAttribute("XP") or 0) + xp)
        if fwProgress then
            pcall(fwProgress.add, p, "xp", xp)
        end
    end
    if giros ~= 0 then
        p:SetAttribute("Giros", (p:GetAttribute("Giros") or 0) + giros)
    end
    levels(p)
    if monedas > 0 or giros > 0 then
        celebrate(p)
    end
    return true
end
local function syncDailyState(p)
    local today = math.floor(os.time() / 86400)
    p:SetAttribute("DiarioDisponible", p:GetAttribute("DiaLogin") ~= today)
    if p:GetAttribute("MisionesDia") ~= today then
        p:SetAttribute("MisionesDia", today)
        p:SetAttribute("MisionesNivel", 1)
        p:SetAttribute("Mision1", 0)
        p:SetAttribute("Mision2", 0)
        p:SetAttribute("Mision3", 0)
        p:SetAttribute("Mision1Reclamada", false)
        p:SetAttribute("Mision2Reclamada", false)
        p:SetAttribute("Mision3Reclamada", false)
    elseif not p:GetAttribute("MisionesNivel") then
        p:SetAttribute("MisionesNivel", 1)
    end
    p:SetAttribute("SesionInicio", workspace:GetServerTimeNow())
    p:SetAttribute("PlaytimeMask", 0)
    p:SetAttribute("PlaytimeCiclo", 1)
    if sessions[p] then
        sessions[p].joinedAt = os.clock()
        sessions[p].playtimeMask = 0
        sessions[p].playtimeCycle = 1
    end
end
function P.resetStreak(p)
    if p and p:GetAttribute("Perfil") and (p:GetAttribute("RachaEscapes") or 0) > 0 then
        p:SetAttribute("RachaEscapes", 0)
    end
end
local function addQuestProgress(p, slot, amount)
    local defs = questDefsFor(p)
    local def = defs[slot]
    if not def or p:GetAttribute("Mision" .. slot .. "Reclamada") then
        return
    end
    local keyAttr = "Mision" .. slot
    local cur = p:GetAttribute(keyAttr) or 0
    if cur < def.goal then
        p:SetAttribute(keyAttr, math.min(def.goal, cur + amount))
    end
end
-- Solo los controladores del servidor otorgan premios. Nunca se recibe un importe del cliente.
local rng = Random.new()
function P.award(p, mode, reason)
    local rules = catalog.modos[mode]
    local prize = rules and rules.premios[reason]
    if not prize or not p:GetAttribute("Perfil") then
        return false
    end
    local coins = prize.max and rng:NextInteger(prize.monedas, prize.max) or prize.monedas
    local xp = prize.xp or 0
    if prize.escape then
        p.leaderstats.Escapes.Value += 1
        if p.leaderstats.Escapes.Value == 1 then
            P.awardBadge(p, "PrimerEscape")
        end
        if mode ~= "Ciudad" then
            local streak = (p:GetAttribute("RachaEscapes") or 0) + 1
            p:SetAttribute("RachaEscapes", streak)
            if streak > 1 and coins > 0 then
                local bonusPct = math.min(streak - 1, 5) * 10
                coins += math.floor(coins * bonusPct / 100)
                local partida = game:GetService("ReplicatedStorage"):FindFirstChild("Partida")
                local av = (roundState and roundState:FindFirstChild("Aviso"))
                    or (partida and partida:FindFirstChild("Aviso"))
                if av then
                    av:FireClient(p, string.format("🔥 ¡RACHA DE %d ESCAPES! +%d%% ◆", streak, bonusPct))
                end
            end
        end
        if (p:GetAttribute("RachaEscapes") or 0) >= 3 then
            P.awardBadge(p, "Racha3")
        end
        addQuestProgress(p, 1, 1)
    end
    if mode == "Ciudad" and reason == "RangoS" then
        P.awardBadge(p, "RangoSCiudad")
    end
    if reason == "Esquive" or reason == "Llave" or reason == "Generador" or reason == "Sello" then
        addQuestProgress(p, 2, 1)
    end
    if coins > 0 then
        addQuestProgress(p, 3, coins)
    end
    if prize.giros then
        p:SetAttribute("Giros", (p:GetAttribute("Giros") or 0) + prize.giros)
    end
    p:SetAttribute("Monedas", (p:GetAttribute("Monedas") or 0) + coins)
    if coins > 0 then
        p:SetAttribute("RoundRewards", (p:GetAttribute("RoundRewards") or 0) + coins)
    end
    p.leaderstats.Ganadas.Value += coins
    p:SetAttribute("XP", (p:GetAttribute("XP") or 0) + xp)
    if fwEconomy and coins ~= 0 then
        pcall(fwEconomy.add, p, coins, reason)
    end
    if fwProgress then
        if xp ~= 0 then
            pcall(fwProgress.add, p, "xp", xp)
        end
        if coins ~= 0 then
            pcall(fwProgress.add, p, "ganadas", coins)
        end
        if prize.escape then
            pcall(fwProgress.add, p, "escapes", 1)
        end
        if reason == "Llave" then
            pcall(fwProgress.add, p, "llaves", 1)
        end
    end
    levels(p)
    return true
end
function P.pay(p, price, state)
    local n = p:GetAttribute("Monedas") or 0
    if not p:GetAttribute("Perfil") or n < price then
        state.Aviso:FireClient(p, "Te faltan monedas.")
        return false
    end
    p:SetAttribute("Monedas", n - price)
    if fwEconomy and price ~= 0 then
        pcall(fwEconomy.add, p, -price, "purchase")
    end
    return true
end
local function premium(p)
    p:SetAttribute("Pase", true)
    p:SetAttribute("Alfombra", true)
    levels(p)
end
function P.exchange(p, id, state)
    if state:GetAttribute("Fase") ~= "Plaza" or not p:GetAttribute("Perfil") then
        return
    end
    if id == "Demo" then
        if catalog.simulacion and not p:GetAttribute("Pase") then
            premium(p)
            state.Aviso:FireClient(p, "Pase de prueba activo • Sin cobros")
        end
        return
    end
    for _, item in catalog.items do
        if item.id == id then
            if not p:GetAttribute(id) then
                if not item.price or not P.pay(p, item.price, state) then
                    return
                end
                p:SetAttribute(id, true)
            end
            p:SetAttribute(item.slot, p:GetAttribute(item.slot) ~= id and id or nil)
            return
        end
    end
end
local function save(p, quit)
    local s = sessions[p]
    if not s or demo then
        return
    end
    if quit then
        s.quit = true
    end
    while s.saving and quit do
        task.wait(0.1)
    end
    if s.saving or sessions[p] ~= s then
        return
    end
    s.saving = true
    local tab = { Escapes = p.leaderstats.Escapes.Value, Ganadas = p.leaderstats.Ganadas.Value }
    for _, k in fields do
        tab[k] = p:GetAttribute(k)
    end
    -- Conservar el perfil real y aislar las recompensas simuladas de cada sesión.
    if catalog.simulacion then
        if tab.TrajeActivo == 5 then
            tab.TrajeActivo = 0
        end
        if tab.Vuelo == "Alfombra" then
            tab.Vuelo = nil
        end
        if tab.Pet == "Rey" then
            tab.Pet = nil
        end
        if tab.Cabeza == "Corona" then
            tab.Cabeza = nil
        end
    end
    if not quit then
        tab.server = key
        tab.untilTime = os.time() + 150
    end
    for i = 1, 3 do
        local ok, data = pcall(function()
            return db:UpdateAsync("u" .. p.UserId, function(old)
                if not old or old.server ~= key then
                    return nil
                end
                -- Otros modos pueden tener campos propios. Solo reemplazar los de este perfil.
                for _, field in fields do
                    old[field] = tab[field]
                end
                old.Escapes, old.Ganadas = tab.Escapes, tab.Ganadas
                old.server, old.untilTime = tab.server, tab.untilTime
                return old
            end)
        end)
        if ok and data then
            s.expires = tab.untilTime
            break
        end
        if i < 3 then
            task.wait(i)
        else
            warn("No se pudo guardar el perfil", p.UserId)
        end
    end
    if quit then
        sessions[p] = nil
    end
    s.saving = false
end
local function init(p)
    local stats = p:WaitForChild("leaderstats")
    if p:GetAttribute("Cargando") then
        return
    end
    p:SetAttribute("Cargando", true)
    local tab = {}
    if not demo then
        tab = nil
        for i = 1, 5 do
            local ok, data = pcall(function()
                return db:UpdateAsync("u" .. p.UserId, function(old)
                    old = old or {}
                    if old.server and old.server ~= key and (old.untilTime or 0) > os.time() then
                        return nil
                    end
                    old.server = key
                    old.untilTime = os.time() + 150
                    return old
                end)
            end)
            if ok and data then
                tab = data
                break
            end
            task.wait(2 * i)
        end
        if not tab then
            p:Kick("No se pudo abrir tu progreso. Volvé a entrar.")
            return
        end
    end
    sessions[p] = { expires = tab.untilTime }
    stats.Escapes.Value = tab.Escapes or 0
    stats.Ganadas.Value = tab.Ganadas or 0
    for _, k in fields do
        if tab[k] ~= nil and not (k == "TrajeActivo" and tab[k] == 5) then
            p:SetAttribute(k, tab[k])
        end
    end
    if tab.Giros == nil then
        p:SetAttribute("Giros", 1)
    end
    for _, attr in { "TagsOwned", "EstadosOwned", "TagActivo", "EstadoActivo" } do
        if type(p:GetAttribute(attr)) ~= "string" then
            p:SetAttribute(attr, "")
        end
    end
    if catalog.ventas then
        task.spawn(function()
            for passId, entry in TagsCatalog.byPassId do
                local ok, owns = pcall(ms.UserOwnsGamePassAsync, ms, p.UserId, passId)
                if ok and owns and p.Parent == Players then
                    local attr = if entry.kind == "tag" then "TagsOwned" else "EstadosOwned"
                    p:SetAttribute(attr, TagsCatalog.addOwned(p:GetAttribute(attr), entry.item.id))
                end
            end
        end)
    end
    for _, slot in { "Espalda", "Cabeza", "Pet", "Vuelo" } do
        local item = p:GetAttribute(slot)
        if item and not p:GetAttribute(item) then
            p:SetAttribute(slot, nil)
        end
    end
    if tab.TrajeActivo == 5 then
        p:SetAttribute("TrajeActivo", 0)
    end
    if tab.RachaEscapes == nil then
        p:SetAttribute("RachaEscapes", 0)
    end
    if tab.RachaDiaria == nil then
        p:SetAttribute("RachaDiaria", 0)
    end
    if tab.CodigosCanjeados == nil then
        p:SetAttribute("CodigosCanjeados", "")
    end
    p:SetAttribute("Perfil", true)
    syncDailyState(p)
    if not p.Parent then
        save(p, true)
        return
    end
    if not demo and not catalog.simulacion and game.GameId == 10790258069 and catalog.paseId > 0 then
        local ok, has
        local delay = 2
        repeat
            ok, has = pcall(ms.UserOwnsGamePassAsync, ms, p.UserId, catalog.paseId)
            if not ok then
                task.wait(delay)
                delay = math.min(30, delay * 2)
            end
            if p.Parent ~= Players or not sessions[p] then
                return
            end
        until ok
        if has then
            premium(p)
            if tab.TrajeActivo == 5 and p:GetAttribute("Traje5") then
                p:SetAttribute("TrajeActivo", 5)
            end
            for _, slot in { "Cabeza", "Pet", "Vuelo" } do
                if tab[slot] and p:GetAttribute(tab[slot]) then
                    p:SetAttribute(slot, tab[slot])
                end
            end
        end
        p:SetAttribute("PaseVerificado", true)
    end
end
function P.start(state)
    roundState = state
    if state then
        local retRemote = state:FindFirstChild("Retencion")
        if not retRemote then
            retRemote = Instance.new("RemoteEvent")
            retRemote.Name = "Retencion"
            retRemote.Parent = state
        end
        retRemote.OnServerEvent:Connect(function(p, action, arg1, arg2)
            local s = sessions[p]
            if not s or not p:GetAttribute("Perfil") or type(action) ~= "string" then
                return
            end
            if action == "pref" then
                if type(arg1) == "string" and ALLOWED_LANGS[arg1] then
                    p:SetAttribute("Idioma", arg1)
                end
                if type(arg2) == "boolean" then
                    p:SetAttribute("MusicaSilenciada", arg2)
                end
            elseif action == "playtime" then
                local tier = tonumber(arg1)
                if not tier or tier % 1 ~= 0 or tier < 1 or tier > #PLAYTIME_TIERS then
                    return
                end
                local def = PLAYTIME_TIERS[tier]
                local bit = bit32.lshift(1, tier - 1)
                if bit32.band(s.playtimeMask or 0, bit) ~= 0 then
                    return
                end
                if os.clock() - (s.joinedAt or os.clock()) < def.secs then
                    return
                end
                local cycle = math.max(1, s.playtimeCycle or 1)
                local mult = math.min(2.0, 1 + (cycle - 1) * 0.25)
                s.playtimeMask = bit32.bor(s.playtimeMask or 0, bit)
                grantDirect(
                    p,
                    math.floor(def.monedas * mult),
                    math.floor(def.xp * mult),
                    def.giros,
                    "playtime_" .. tier
                )
                if s.playtimeMask == 15 then
                    grantDirect(p, 35, 45, 1, "playtime_cycle_" .. cycle)
                    s.playtimeCycle = cycle + 1
                    s.playtimeMask = 0
                    s.joinedAt = os.clock()
                    p:SetAttribute("PlaytimeCiclo", s.playtimeCycle)
                    p:SetAttribute("PlaytimeMask", 0)
                    p:SetAttribute("SesionInicio", workspace:GetServerTimeNow())
                    state.Aviso:FireClient(p, "¡Ciclo completado! +35 ◆ +1 🎡 • Nuevo ciclo")
                else
                    p:SetAttribute("PlaytimeMask", s.playtimeMask)
                    state.Aviso:FireClient(p, "¡Recompensa reclamada!")
                end
            elseif action == "daily" then
                local today = math.floor(os.time() / 86400)
                local lastDay = p:GetAttribute("DiaLogin")
                if lastDay == today then
                    return
                end
                local prevStreak = p:GetAttribute("RachaDiaria") or 0
                local newStreak = if lastDay == today - 1 then (prevStreak % #DAILY_REWARDS) + 1 else 1
                p:SetAttribute("DiaLogin", today)
                p:SetAttribute("RachaDiaria", newStreak)
                p:SetAttribute("DiarioDisponible", false)
                local rew = DAILY_REWARDS[newStreak]
                grantDirect(p, rew.monedas, rew.xp, rew.giros, "daily_" .. newStreak)
                state.Aviso:FireClient(p, "¡Racha diaria reclamada!")
            elseif action == "quest" then
                local slot = tonumber(arg1)
                local defs, lvl = questDefsFor(p)
                if not slot or slot % 1 ~= 0 or slot < 1 or slot > #defs then
                    return
                end
                local def = defs[slot]
                if p:GetAttribute("Mision" .. slot .. "Reclamada") then
                    return
                end
                if (p:GetAttribute("Mision" .. slot) or 0) < def.goal then
                    return
                end
                p:SetAttribute("Mision" .. slot .. "Reclamada", true)
                grantDirect(p, def.monedas, def.xp, def.giros, "quest_" .. lvl .. "_" .. slot)
                local allClaimed = p:GetAttribute("Mision1Reclamada") == true
                    and p:GetAttribute("Mision2Reclamada") == true
                    and p:GetAttribute("Mision3Reclamada") == true
                if allClaimed then
                    local bonus = QUEST_TIER_BONUS[lvl]
                    if bonus then
                        grantDirect(p, bonus.monedas, bonus.xp, bonus.giros, "quest_tier_" .. lvl)
                    end
                    if lvl < #QUEST_TIERS then
                        p:SetAttribute("MisionesNivel", lvl + 1)
                        p:SetAttribute("Mision1", 0)
                        p:SetAttribute("Mision2", 0)
                        p:SetAttribute("Mision3", 0)
                        p:SetAttribute("Mision1Reclamada", false)
                        p:SetAttribute("Mision2Reclamada", false)
                        p:SetAttribute("Mision3Reclamada", false)
                    end
                    state.Aviso:FireClient(p, bonus and bonus.msg or "¡Misión completada!")
                else
                    state.Aviso:FireClient(p, "¡Misión completada!")
                end
            elseif action == "code" then
                if type(arg1) ~= "string" then
                    return
                end
                local code = string.upper(string.match(arg1, "^%s*(.-)%s*$") or "")
                local rew = CODES[code]
                if not rew then
                    state.Aviso:FireClient(p, "Código inválido.")
                    return
                end
                local raw = tostring(p:GetAttribute("CodigosCanjeados") or "")
                local usedList = "|" .. raw .. "|"
                if string.find(usedList, "|" .. code .. "|", 1, true) then
                    state.Aviso:FireClient(p, "Ya usaste ese código.")
                    return
                end
                local nextRaw = if raw == "" then code else raw .. "|" .. code
                p:SetAttribute("CodigosCanjeados", nextRaw)
                grantDirect(p, rew.monedas, rew.xp, rew.giros, "code_" .. code)
                state.Aviso:FireClient(p, "¡Código canjeado!")
            elseif action == "tag_buy" then
                local item = TagsCatalog.getTag(arg1)
                if not item then
                    return
                end
                local owned = p:GetAttribute("TagsOwned") or ""
                if TagsCatalog.hasOwned(owned, item.id) then
                    p:SetAttribute("TagActivo", item.id)
                    return
                end
                if catalog.simulacion then
                    p:SetAttribute("TagsOwned", TagsCatalog.addOwned(owned, item.id))
                    p:SetAttribute("TagActivo", item.id)
                    celebrate(p)
                    state.Aviso:FireClient(p, "¡Tag desbloqueado!")
                elseif catalog.ventas and item.passId and item.passId > 0 then
                    pcall(ms.PromptGamePassPurchase, ms, p, item.passId)
                else
                    state.Aviso:FireClient(p, "Próximamente")
                end
            elseif action == "tag_equip" then
                if arg1 == "" or arg1 == nil or arg1 == p:GetAttribute("TagActivo") then
                    p:SetAttribute("TagActivo", "")
                elseif
                    type(arg1) == "string"
                    and TagsCatalog.getTag(arg1)
                    and TagsCatalog.hasOwned(p:GetAttribute("TagsOwned"), arg1)
                then
                    p:SetAttribute("TagActivo", arg1)
                end
            elseif action == "status_buy" then
                local item = TagsCatalog.getStatus(arg1)
                if not item then
                    return
                end
                local owned = p:GetAttribute("EstadosOwned") or ""
                if TagsCatalog.hasOwned(owned, item.id) then
                    p:SetAttribute("EstadoActivo", item.id)
                    return
                end
                if catalog.simulacion then
                    p:SetAttribute("EstadosOwned", TagsCatalog.addOwned(owned, item.id))
                    p:SetAttribute("EstadoActivo", item.id)
                    celebrate(p)
                    state.Aviso:FireClient(p, "¡Estado desbloqueado!")
                elseif catalog.ventas and item.passId and item.passId > 0 then
                    pcall(ms.PromptGamePassPurchase, ms, p, item.passId)
                else
                    state.Aviso:FireClient(p, "Próximamente")
                end
            elseif action == "status_equip" then
                if arg1 == "" or arg1 == nil or arg1 == p:GetAttribute("EstadoActivo") then
                    p:SetAttribute("EstadoActivo", "")
                elseif
                    type(arg1) == "string"
                    and TagsCatalog.getStatus(arg1)
                    and TagsCatalog.hasOwned(p:GetAttribute("EstadosOwned"), arg1)
                then
                    p:SetAttribute("EstadoActivo", arg1)
                end
            end
        end)
    end
    local town = workspace:FindFirstChild("Pueblo")
    local fair = town and town:FindFirstChild("Feria")
    if fair then
        local rows = { Escapes = {}, Ganadas = {} }
        for _, o in fair:GetChildren() do
            if o.Name == "Fila" then
                rows[o:GetAttribute("Tabla")][o:GetAttribute("Fila")] = o.SurfaceGui.TextLabel
            end
        end
        task.spawn(function()
            while true do
                if fair.Parent == town then
                    for k, list in rows do
                        local data = {}
                        for _, p in Players:GetPlayers() do
                            if p:GetAttribute("Perfil") then
                                table.insert(data, { p.Name, p.leaderstats[k].Value })
                            end
                        end
                        table.sort(data, function(a, b)
                            if a[2] == b[2] then
                                return a[1] < b[1]
                            end
                            return a[2] > b[2]
                        end)
                        for i, label in list do
                            local a = data[i]
                            label.Text = i .. "    " .. (a and a[1] .. "    •    " .. a[2] or "—")
                        end
                    end
                end
                task.wait(2)
            end
        end)
    end
    Players.PlayerAdded:Connect(init)
    for _, p in Players:GetPlayers() do
        task.spawn(init, p)
    end
    Players.PlayerRemoving:Connect(function(p)
        if demo then
            sessions[p] = nil
        else
            save(p, true)
        end
    end)
    if demo then
        return
    end
    ms.PromptGamePassPurchaseFinished:Connect(function(p, id, ok)
        if not ok or not p:GetAttribute("Perfil") then
            return
        end
        if catalog.ventas and id == catalog.paseId and id > 0 then
            premium(p)
            return
        end
        local tagEntry = TagsCatalog.byPassId[id]
        if catalog.ventas and tagEntry then
            if tagEntry.kind == "tag" then
                p:SetAttribute("TagsOwned", TagsCatalog.addOwned(p:GetAttribute("TagsOwned"), tagEntry.item.id))
                p:SetAttribute("TagActivo", tagEntry.item.id)
                celebrate(p)
                if state and state:FindFirstChild("Aviso") then
                    state.Aviso:FireClient(p, "¡Tag desbloqueado!")
                end
            else
                p:SetAttribute("EstadosOwned", TagsCatalog.addOwned(p:GetAttribute("EstadosOwned"), tagEntry.item.id))
                p:SetAttribute("EstadoActivo", tagEntry.item.id)
                celebrate(p)
                if state and state:FindFirstChild("Aviso") then
                    state.Aviso:FireClient(p, "¡Estado desbloqueado!")
                end
            end
        end
    end)
    task.spawn(function()
        while true do
            task.wait(42)
            for p, s in sessions do
                if not s.quit then
                    if os.time() > s.expires - 10 then
                        p:Kick("Se interrumpió el guardado. Volvé a entrar.")
                    else
                        task.spawn(save, p, false)
                    end
                end
            end
        end
    end)
    game:BindToClose(function()
        for p, s in sessions do
            if not s.quit then
                task.spawn(save, p, true)
            end
        end
        while next(sessions) do
            task.wait(0.1)
        end
    end)
end
return P
