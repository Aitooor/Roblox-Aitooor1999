local Players = game.Players

local catalog =
    require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Catalogo)
local ms = game:GetService("MarketplaceService")
local demo = game:GetService("RunService"):IsStudio() or game.GameId == 0
local db = not demo and game:GetService("DataStoreService"):GetDataStore("FeriaInvierno_01")
local key = game.JobId
local sessions = {}
local P = {}
local fwEconomy, fwProgress = nil, nil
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
    "Pet",
    "Vuelo",
    "Espalda",
    "Cabeza",
    "TrajeActivo",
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
    for _, slot in { "Espalda", "Cabeza", "Pet", "Vuelo" } do
        local item = p:GetAttribute(slot)
        if item and not p:GetAttribute(item) then
            p:SetAttribute(slot, nil)
        end
    end
    if tab.TrajeActivo == 5 then
        p:SetAttribute("TrajeActivo", 0)
    end
    p:SetAttribute("Perfil", true)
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
function P.start(_state)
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
        if catalog.ventas and ok and id == catalog.paseId and id > 0 and p:GetAttribute("Perfil") then
            premium(p)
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
