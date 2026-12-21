local Reservation = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("Framework")
        :WaitForChild("Capability")
        :WaitForChild("ReceiptLedger")
        :WaitForChild("Reservation")
)
local clearance = require(game.ReplicatedStorage.Framework.Capability.FlightController.Clearance)
local FlightMath = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("Framework")
        :WaitForChild("Capability")
        :WaitForChild("FlightController")
        :WaitForChild("FlightMath")
)
local RS, Players = game.ReplicatedStorage, game.Players
local catalog =
    require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Catalogo)
local config = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Productos")
)
local Desbloqueos = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Desbloqueos")
)
local ms = game:GetService("MarketplaceService")
local demo = catalog.simulacion
local store = not demo and game:GetService("DataStoreService"):GetDataStore("EquipoPueblo_v1")
local cache = {}
local byId = {}
for key, item in config do
    if item.id > 0 then
        byId[item.id] = { key = key, amount = 1 }
    end
    if item.packs then
        for qty, packId in item.packs do
            if packId > 0 then
                byId[packId] = { key = key, amount = qty }
            end
        end
    end
end
local unlockById = {}
for uKey, uDef in Desbloqueos do
    if uDef.id and uDef.id > 0 then
        unlockById[uDef.id] = uKey
    end
end
local P = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Progreso
)
local A = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Arte
)
local C, V = CFrame.new, Vector3.new
local dress = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").Vestuario
)
local MorphR15 = require(
    game:GetService("ServerScriptService")
        :WaitForChild("Games")
        :WaitForChild("EscapaPuebloTest")
        :WaitForChild("Modules").MorphR15
)
local function costume(p, id)
    local ch = p.Character
    if not ch then
        return nil
    end
    if MorphR15.hasSkin(id) or (id == 0 and ch:GetAttribute("SkinR15Id")) then
        return MorphR15.apply(p, id, p:GetAttribute("TrajeVariante") or 1)
    end
    return dress(ch, id)
end
local roundState
local function grantUnlock(p, unlockKey)
    local def = Desbloqueos[unlockKey]
    if not def or not p:GetAttribute("Perfil") then
        return false
    end
    if def.kind == "giro" then
        p:SetAttribute("Giros", (p:GetAttribute("Giros") or 0) + 1)
    elseif def.kind == "emote" then
        if p:GetAttribute(def.attr) == true then
            p:SetAttribute("Monedas", (p:GetAttribute("Monedas") or 0) + def.coins)
        else
            p:SetAttribute(def.attr, true)
        end
    elseif def.kind == "premio" then
        if p:GetAttribute(def.itemId) == true then
            p:SetAttribute("Monedas", (p:GetAttribute("Monedas") or 0) + def.coins)
        else
            p:SetAttribute(def.itemId, true)
            p:SetAttribute(def.slot, def.itemId)
        end
    elseif def.kind == "traje" then
        local flag = "Traje" .. def.suit
        if p:GetAttribute(flag) == true then
            p:SetAttribute("Monedas", (p:GetAttribute("Monedas") or 0) + def.coins)
        else
            p:SetAttribute(flag, true)
            p:SetAttribute("Vale" .. def.suit, 0)
            p:SetAttribute("TrajeActivo", def.suit)
        end
    else
        return false
    end
    if roundState and roundState:FindFirstChild("Aviso") then
        roundState.Aviso:FireClient(p, "¡Desbloqueado!")
    end
    return true
end
local function showBlaster(p)
    local ch = p.Character
    if not ch then
        return
    end
    local old = ch:FindFirstChild("PistolaDeLuz")
    local hand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
    local phase = roundState and roundState:GetAttribute("Fase")
    if
        (phase ~= "Casa" and phase ~= "Noche")
        or (p:GetAttribute("Luz") or 0) <= 0
        or p:GetAttribute("Gano")
        or p:GetAttribute("EnEspera")
        or p:GetAttribute("Fuera")
        or p:GetAttribute("EnCiudad")
        or p:GetAttribute("EnCeredy")
        or not p:GetAttribute("Activo")
    then
        if old then
            old:Destroy()
        end
        return
    end
    if old or not hand then
        return
    end
    local m = A.model(ch, "PistolaDeLuz")
    local b = A.kit(m, hand.CFrame * C(0, hand.Name == "RightHand" and 0 or -0.88, -0.25))
    b("Empuñadura", 0, 0, 0, 0.38, 0.86, 0.44, "202139", "Metal")
    b("Cañón", 0, 0.45, -0.39, 0.58, 0.56, 1.39, "e83045")
    b("Batería", 0, 0.48, -0.61, 0.61, 0.23, 0.45, "61ffe3", "Neon")
    b("Boca", 0, 0.45, -1.17, 0.63, 0.57, 0.26, "ffad33")
    b("Cristal", 0, 0.45, -1.35, 0.46, 0.42, 0.17, "84efff", "Neon")
    for _, part in m:GetChildren() do
        part.Anchored = false
        part.Massless = true
        local w = Instance.new("WeldConstraint")
        w.Parent = part
        w.Part0 = hand
        w.Part1 = part
    end
end
local function sync(p, data)
    for key in config do
        p:SetAttribute(key, data[key] or 0)
    end
    showBlaster(p)
end
-- La compra y su recibo se guardan juntos. Un uso queda reservado hasta
-- confirmar el efecto. Si se pierde el servidor, recuperarlo al vencer.
local function inventory(tab, now)
    return Reservation.normalize(tab, config, now)
end
local function saveInventory(userId, d, apply)
    local ok, result = pcall(function()
        if demo then
            return apply(d.data)
        end
        return store:UpdateAsync("u" .. userId, apply)
    end)
    if ok and result then
        d.data = result
        return true
    end
    return false
end
local function unlock(p, d)
    d.busy = false
    if cache[p] == d and d.data then
        p:SetAttribute("EquipoListo", true)
        sync(p, d.data)
    end
end
local function change(p, key, receipt, amount)
    local d = cache[p]
    if not d or d.busy then
        return false
    end
    if key and (not config[key] or type(receipt) ~= "string" or receipt == "") then
        return false
    end
    local add = math.clamp(math.floor(tonumber(amount) or 1), 1, 10)
    d.busy = true
    local saved = saveInventory(p.UserId, d, function(tab)
        tab = inventory(tab, os.time())
        if key then
            local previous = tab.receipts[receipt]
            if previous and previous ~= true and previous ~= key then
                return nil
            end
            if not previous then
                tab.receipts[receipt] = key
                tab[key] += add
            end
        end
        return tab
    end)
    unlock(p, d)
    return saved
end
local function consume(p, key, finish)
    local d = cache[p]
    if not d or d.busy or not config[key] then
        finish(false)
        return
    end
    local userId = p.UserId
    local token = game.HttpService:GenerateGUID(false)
    local expires = os.time() + 90
    d.busy = true
    local held = saveInventory(userId, d, function(tab)
        local now = os.time()
        tab = inventory(tab, now)
        if now >= expires or tab[key] < 1 then
            return nil
        end
        tab[key] -= 1
        tab.usosPendientes[token] = { key = key, untilTime = expires }
        return tab
    end)
    local ready = held and cache[p] == d and p.Parent == Players and os.time() < expires
    local ok, used = pcall(finish, ready)
    local confirmed = ready and ok and used == true
    -- No depender de que el jugador siga conectado para resolver la reserva.
    -- También resolver una primera escritura cuyo resultado se perdió en tránsito.
    for i = 1, 3 do
        local saved = saveInventory(userId, d, function(tab)
            tab = inventory(tab, os.time())
            if tab.usosPendientes[token] then
                if not confirmed then
                    tab[key] += 1
                end
                tab.usosPendientes[token] = nil
            end
            return tab
        end)
        if saved then
            break
        end
        if i < 3 then
            task.wait(i)
        else
            d.refresh = true
            warn("Se verificará la reserva pendiente", userId, key, token)
        end
    end
    unlock(p, d)
    if not ok then
        warn("No se pudo aplicar el artículo", key, used)
    end
end
return function(state, handlers)
    roundState = state
    local function reserve(p, key, offer)
        if offer then
            if key == "Continuacion" then
                return require(RS.Framework.Capability.ReceiptLedger.SecondChance).reserve(p, offer, function()
                    return workspace:GetServerTimeNow()
                end)
            end
            return
        end
        if p:GetAttribute("EnCiudad") then
            return
        end
        local handler = handlers[state:GetAttribute("Modo")]
        if handler and catalog.permite(state, key) then
            return handler(p, key)
        end
    end
    local remote = Instance.new("RemoteEvent")
    remote.Parent = state
    remote.Name = "Tienda"
    local spins = Random.new()
    -- El servidor limita el vuelo a la plaza. El cliente solo pide subir, mantener o bajar.
    local altitude = Instance.new("RemoteEvent")
    altitude.Name = "Altura"
    altitude.Parent = state
    local ceiling = 26
    local function stop(p, d)
        d.direction = 0
        if d.anchor then
            d.anchor:Destroy()
            d.anchor = nil
            d.lift = nil
        end
        if p:GetAttribute("Volando") then
            p:SetAttribute("Volando", false)
        end
    end
    local function eligible(p)
        if p:GetAttribute("EnCiudad") then
            return false
        end
        if p:GetAttribute("EnCeredy") then
            return false
        end
        return state:GetAttribute("Fase") == "Plaza"
            and p:GetAttribute("Activo")
            and p:GetAttribute("Perfil")
            and p:GetAttribute("Pase")
            and p:GetAttribute("Alfombra")
            and p:GetAttribute("Vuelo") == "Alfombra"
    end
    altitude.OnServerEvent:Connect(function(p, dir)
        local d = cache[p]
        if not d or not FlightMath.validInput(dir) or not eligible(p) then
            return
        end
        d.direction = dir
        d.lastInput = os.clock()
        if dir == 1 then
            d.landed = false
        end
    end)
    state:GetAttributeChangedSignal("Fase"):Connect(function()
        for p, d in cache do
            showBlaster(p)
            stop(p, d)
            d.landed = false
        end
    end)
    local function fly(p, d, dt)
        if not eligible(p) then
            if d.anchor then
                stop(p, d)
            end
            return
        end
        local ch = p.Character
        local r = ch and ch:FindFirstChild("HumanoidRootPart")
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        if not r or r.Anchored or not h or h.Health <= 0 or h.Sit or h.SeatPart then
            stop(p, d)
            return
        end
        if d.landed then
            return
        end
        local leg = ch:FindFirstChild("Left Leg")
        local feet = h.HipHeight + r.Size.Y * 0.5 + (leg and leg.Size.Y or 0)
        if not d.anchor or d.anchor.Parent ~= r then
            local a = Instance.new("Attachment")
            a.Name = "AnclajeAlfombra"
            local lift = Instance.new("AlignPosition")
            lift.Name = "Sustentacion"
            lift.Mode = Enum.PositionAlignmentMode.OneAttachment
            lift.Attachment0 = a
            lift.ApplyAtCenterOfMass = true
            lift.ForceLimitMode = Enum.ForceLimitMode.PerAxis
            lift.ForceRelativeTo = Enum.ActuatorRelativeTo.World
            lift.MaxAxesForce = V(0, math.max(r.AssemblyMass, 1) * (workspace.Gravity + 260), 0)
            lift.MaxVelocity = 16
            lift.Responsiveness = 22
            d.y = clearance(r, FlightMath.initialAltitude(r.Position.Y, feet, ceiling, 6))
            a:SetAttribute("DestinoY", d.y)
            lift.Position = r.Position
            lift.Parent = a
            a.Parent = r
            d.anchor = a
            d.lift = lift
            d.takeoffUntil = os.clock() + 0.45
            p:SetAttribute("Volando", true)
        end
        local dir = os.clock() - (d.lastInput or -1) < 0.65 and d.direction or 0
        if dir ~= 0 then
            d.y = FlightMath.stepAltitude(d.y, dir, dt, feet, ceiling, 14)
        end
        d.y = math.max(feet - 0.5, clearance(r, d.y))
        if d.anchor:GetAttribute("DestinoY") ~= d.y then
            d.anchor:SetAttribute("DestinoY", d.y)
        end
        -- También se puede aterrizar sobre un techo o una plataforma.
        if
            (os.clock() >= (d.takeoffUntil or 0) or dir < 0)
            and FlightMath.shouldLand(d.y, r.Position.Y, dir, feet, h.FloorMaterial ~= Enum.Material.Air)
        then
            d.landed = true
            stop(p, d)
        end
    end
    game:GetService("RunService").Heartbeat:Connect(function(dt)
        for p, d in cache do
            fly(p, d, dt)
        end
    end)
    local function init(p)
        if cache[p] then
            return
        end
        local d = { last = -1, suit = 0 }
        cache[p] = d
        p.CharacterAdded:Connect(function()
            d.landed = false
            stop(p, d)
        end)
        p:GetAttributeChangedSignal("Vuelo"):Connect(function()
            d.landed = false
            if p:GetAttribute("Vuelo") ~= "Alfombra" then
                stop(p, d)
            end
        end)
        local function syncSuit()
            d.suit = p:GetAttribute("TrajeActivo") or 0
            costume(p, d.suit)
        end
        p:GetAttributeChangedSignal("TrajeActivo"):Connect(syncSuit)
        p:GetAttributeChangedSignal("TrajeVariante"):Connect(syncSuit)
        if p:GetAttribute("TrajeActivo") then
            syncSuit()
        end
        p:GetAttributeChangedSignal("Vuelo"):Connect(function()
            stop(p, d)
            d.landed = false
        end)
        p.CharacterRemoving:Connect(function()
            stop(p, d)
            d.landed = false
        end)
        for _, flag in { "Gano", "EnEspera", "Fuera", "EnCiudad", "EnCeredy", "Activo", "Luz" } do
            p:GetAttributeChangedSignal(flag):Connect(function()
                showBlaster(p)
            end)
        end
        p.CharacterAdded:Connect(function(ch)
            if ch:GetAttribute("SkinR15Swap") then
                task.defer(showBlaster, p)
                return
            end
            ch:WaitForChild("Head", 8)
            task.wait(0.25)
            if p.Character == ch then
                costume(p, d.suit)
                showBlaster(p)
            end
        end)
        if demo then
            change(p)
        else
            task.spawn(function()
                local delay = 2
                while cache[p] == d do
                    local needsLoad = not d.data or d.refresh
                    if d.data then
                        for _, hold in d.data.usosPendientes do
                            if hold.untilTime <= os.time() then
                                needsLoad = true
                                break
                            end
                        end
                    end
                    if needsLoad and not d.busy then
                        if change(p) then
                            d.refresh = false
                            delay = 2
                        else
                            delay = math.min(delay * 2, 30)
                        end
                    end
                    task.wait(delay)
                end
            end)
        end
    end
    Players.PlayerAdded:Connect(init)
    Players.PlayerRemoving:Connect(function(p)
        if cache[p] then
            stop(p, cache[p])
            cache[p] = nil
        end
    end)
    for _, p in Players:GetPlayers() do
        init(p)
    end
    ms.ProcessReceipt = function(receipt)
        local retry = Enum.ProductPurchaseDecision.NotProcessedYet
        local p = Players:GetPlayerByUserId(receipt.PlayerId)
        local unlockKey = unlockById[receipt.ProductId]
        local entry = byId[receipt.ProductId]
        if not p or demo or game.GameId ~= 10790258069 or (not entry and not unlockKey) then
            return retry
        end
        if type(receipt.PurchaseId) ~= "string" or receipt.PurchaseId == "" then
            return retry
        end
        -- Esperar a que termine la carga inicial del inventario si el recibo llegó al entrar.
        for _ = 1, 60 do
            if not cache[p] or not cache[p].busy then
                break
            end
            task.wait(0.1)
        end
        if unlockKey then
            local d = cache[p]
            if not d or d.busy then
                return retry
            end
            d.busy = true
            local alreadyDone = false
            local saved = saveInventory(p.UserId, d, function(tab)
                tab = inventory(tab, os.time())
                if tab.receipts[receipt.PurchaseId] then
                    alreadyDone = true
                    return tab
                end
                tab.receipts[receipt.PurchaseId] = "unlock:" .. unlockKey
                return tab
            end)
            unlock(p, d)
            if not saved then
                return retry
            end
            if not alreadyDone then
                grantUnlock(p, unlockKey)
            end
            return Enum.ProductPurchaseDecision.PurchaseGranted
        end
        if change(p, entry.key, receipt.PurchaseId, entry.amount) then
            if p.Parent == Players then
                state.Aviso:FireClient(p, "¡Equipo recibido!")
            end
            return Enum.ProductPurchaseDecision.PurchaseGranted
        end
        return retry
    end
    remote.OnServerEvent:Connect(function(p, action, key, offer)
        local d = cache[p]
        if not d or os.clock() - d.last < 0.24 or d.busy then
            return
        end
        d.last = os.clock()
        if not p:GetAttribute("Perfil") or not p:GetAttribute("Activo") then
            return
        end
        if (action == "Girar" or action == "Vestir" or action == "Canje") and state:GetAttribute("Fase") ~= "Plaza" then
            return
        end
        if action == "DesbloquearPrueba" and demo and type(key) == "string" and Desbloqueos[key] then
            grantUnlock(p, key)
        elseif action == "Canje" then
            P.exchange(p, key, state)
        elseif action == "Girar" then
            local free = p:GetAttribute("Giros") or 0
            if os.clock() < (d.nextSpin or 0) then
                return
            end
            if free > 0 and key == "Gratis" then
                p:SetAttribute("Giros", free - 1)
            elseif free == 0 and key == "Extra" then
                if not P.pay(p, catalog.giro, state) then
                    return
                end
            else
                return
            end
            d.nextSpin = os.clock() + 2.6
            local id = spins:NextInteger(1, 4)
            local credit = "Vale" .. id
            local suit = "Traje" .. id
            local old = p:GetAttribute(credit) or 0
            local refund = 0
            if p:GetAttribute(suit) then
                refund = catalog.giro
            else
                local total = old + catalog.abono
                if total >= catalog.trajes[id] then
                    refund = total - catalog.trajes[id]
                    p:SetAttribute(suit, true)
                    p:SetAttribute(credit, 0)
                else
                    p:SetAttribute(credit, total)
                end
            end
            if refund > 0 then
                p:SetAttribute("Monedas", p:GetAttribute("Monedas") + refund)
            end
            remote:FireClient(p, id, refund)
        elseif action == "Vestir" and type(key) == "number" and key >= 0 and key <= 9 and key % 1 == 0 then
            local inPlaza = roundState
                and roundState:GetAttribute("Fase") == "Plaza"
                and not p:GetAttribute("EnCiudad")
                and not p:GetAttribute("EnCeredy")
            if not inPlaza then
                if roundState and roundState:FindFirstChild("Aviso") then
                    roundState.Aviso:FireClient(p, "Solo en la Plaza")
                end
                return
            end
            if key == 5 and not (p:GetAttribute("Pase") and p:GetAttribute("Traje5")) then
                return
            end
            if key > 0 and key ~= 5 and not catalog.trajes[key] then
                return
            end
            if key > 0 and not p:GetAttribute("Traje" .. key) then
                local price = catalog.trajes[key] - (p:GetAttribute("Vale" .. key) or 0)
                if price <= 0 or not P.pay(p, price, state) then
                    return
                end
                p:SetAttribute("Vale" .. key, 0)
                p:SetAttribute("Traje" .. key, true)
            end
            p:SetAttribute("TrajeActivo", key)
        elseif action == "Variante" and type(key) == "number" and key >= 1 and key <= 9 and key % 1 == 0 then
            local inPlaza = roundState
                and roundState:GetAttribute("Fase") == "Plaza"
                and not p:GetAttribute("EnCiudad")
                and not p:GetAttribute("EnCeredy")
            if not inPlaza then
                if roundState and roundState:FindFirstChild("Aviso") then
                    roundState.Aviso:FireClient(p, "Solo en la Plaza")
                end
                return
            end
            local count = MorphR15.variantCount(key)
            if count < 2 or not p:GetAttribute("Traje" .. key) then
                return
            end
            local cur = p:GetAttribute("TrajeVariante") or 1
            local nxt = (cur % count) + 1
            p:SetAttribute("TrajeVariante", nxt)
            if p:GetAttribute("TrajeActivo") ~= key then
                p:SetAttribute("TrajeActivo", key)
            end
        elseif
            config[key]
            and (catalog.permite(state, key, true) or (key == "Continuacion" and offer and p:GetAttribute("EnCiudad")))
        then
            if action == "Prueba" and demo and key == "Continuacion" then
                local finish = reserve(p, key, offer)
                if finish then
                    if (d.data.Continuacion or 0) < 1 then
                        change(p, key, game.HttpService:GenerateGUID(false))
                    end
                    consume(p, key, finish)
                end
            elseif action == "Prueba" and demo then
                local qty = math.clamp(math.floor(tonumber(offer) or 1), 1, 10)
                if change(p, key, game.HttpService:GenerateGUID(false), qty) then
                    state.Aviso:FireClient(p, "¡Equipo recibido!")
                end
            elseif action == "Usar" and d.data and d.data[key] > 0 then
                local finish = reserve(p, key, offer)
                if finish then
                    consume(p, key, finish)
                end
            end
        end
    end)
end
