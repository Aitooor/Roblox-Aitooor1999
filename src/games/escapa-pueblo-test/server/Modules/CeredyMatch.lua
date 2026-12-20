-- Authoritative server engine for Casa 2 (Puerta Violeta — Juegos de Ceredy).
-- Uses GameFramework's SurvivalGames (non-repeating pool + per-match ranking) & RoomVote capabilities.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")

local Games = require(RS:WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("CeredyGames"))
local Session = require(
    RS:WaitForChild("Framework"):WaitForChild("Capability"):WaitForChild("SurvivalGames"):WaitForChild("Session")
)
local Ranking = require(
    RS:WaitForChild("Framework"):WaitForChild("Capability"):WaitForChild("SurvivalGames"):WaitForChild("Ranking")
)
local VoteMath =
    require(RS:WaitForChild("Framework"):WaitForChild("Capability"):WaitForChild("RoomVote"):WaitForChild("VoteMath"))
local Arena = require(script.Parent.CeredyArena)

local V = Vector3.new
local CeredyMatch = {}

local function clock(): number
    return workspace:GetServerTimeNow()
end

local function rootOf(p: Player): BasePart?
    local ch = p.Character
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0 and ch:FindFirstChild("HumanoidRootPart") :: BasePart? or nil
end

local function winnerTTT(b: { string }): string?
    local lines = {
        { 1, 2, 3 },
        { 4, 5, 6 },
        { 7, 8, 9 },
        { 1, 4, 7 },
        { 2, 5, 8 },
        { 3, 6, 9 },
        { 1, 5, 9 },
        { 3, 5, 7 },
    }
    for _, l in ipairs(lines) do
        local a, c, d = b[l[1]], b[l[2]], b[l[3]]
        if a ~= "" and a == c and c == d then
            return a
        end
    end
    for i = 1, 9 do
        if b[i] == "" then
            return nil
        end
    end
    return "draw"
end

local function ceredyPickTTT(b: { string }, rng: Random): number?
    local lines = {
        { 1, 2, 3 },
        { 4, 5, 6 },
        { 7, 8, 9 },
        { 1, 4, 7 },
        { 2, 5, 8 },
        { 3, 6, 9 },
        { 1, 5, 9 },
        { 3, 5, 7 },
    }
    -- Fair AI: occasionally takes win/block, otherwise random open cell so players have fun!
    if rng:NextNumber() < 0.55 then
        for _, sym in { "O", "X" } do
            for _, l in ipairs(lines) do
                local empty, match = nil, 0
                for _, idx in ipairs(l) do
                    if b[idx] == sym then
                        match += 1
                    elseif b[idx] == "" then
                        empty = idx
                    end
                end
                if match == 2 and empty then
                    return empty
                end
            end
        end
    end
    if b[5] == "" and rng:NextNumber() < 0.45 then
        return 5
    end
    local open = {}
    for i = 1, 9 do
        if b[i] == "" then
            table.insert(open, i)
        end
    end
    return #open > 0 and open[rng:NextInteger(1, #open)] or nil
end

function CeredyMatch.start(_partState: Folder, _economyApi: any, progressApi: any)
    local town = workspace:WaitForChild("Pueblo")
    local casa2 = town:WaitForChild("Casas"):WaitForChild("Casa 2")
    local purpleDoor = casa2:WaitForChild("Entrada") :: BasePart
    local arena = Arena.build()
    local Forest = require(script.Parent.CeredyForest)
    local forest = Forest.build()
    local forestStatus = {}
    local forestCount = 0
    local forestWon = 0
    local function roam(p)
        local r = rootOf(p)
        if r then
            r.Anchored = false
        end
    end
    local rng = Random.new()

    -- Remove any existing Clausura planks blocking Casa 2 (in case loaded from an older place)
    local fest = town:FindFirstChild("Festival")
    if fest then
        for _, ch in ipairs(fest:GetChildren()) do
            if ch:IsA("BasePart") then
                if ch.Name == "Clausura" and (ch.Position - purpleDoor.Position).Magnitude < 6 then
                    ch:Destroy()
                elseif ch.Name == "Nombre" and (ch.Position - purpleDoor.Position).Magnitude < 12 then
                    local lbl = ch:FindFirstChildWhichIsA("TextLabel", true)
                    if lbl then
                        lbl.Text = "JUEGOS DE CEREDY"
                    end
                elseif ch.Name == "Misterio" and (ch.Position - purpleDoor.Position).Magnitude < 14 then
                    local lbl = ch:FindFirstChildWhichIsA("TextLabel", true)
                    if lbl then
                        lbl.Text = "♠"
                    end
                end
            end
        end
    end

    -- Remote channel inside ReplicatedStorage.Ceredy
    local existingNet = RS:FindFirstChild("Ceredy")
    if existingNet then
        existingNet:Destroy()
    end
    local net = Instance.new("Folder")
    net.Name = "Ceredy"
    net.Parent = RS
    local actionRemote = Instance.new("RemoteEvent")
    actionRemote.Name = "Action"
    actionRemote.Parent = net
    local syncRemote = Instance.new("RemoteEvent")
    syncRemote.Name = "Sync"
    syncRemote.Parent = net

    -- Ensure prompt on Casa 2
    local oldPrompt = purpleDoor:FindFirstChild("EntrarCeredy")
    if oldPrompt then
        oldPrompt:Destroy()
    end
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "EntrarCeredy"
    prompt.ActionText = "Jugar contra Ceredy"
    prompt.ObjectText = "Puerta Violeta • Casa 2"
    prompt.HoldDuration = 0.25
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 10
    prompt.Parent = purpleDoor

    -- Match state
    local phase = "Idle" -- Idle | Lobby | Pick | Play | Result | Ranking
    local deadline = 0
    local entrants: { [Player]: boolean } = {}
    local session: any = nil
    local pickerUserId: number? = nil
    local chosen, secret
    local slots = {}
    local awards = require(script.Parent.Progreso)
    local roundData: { [Player]: any } = {}
    local roundMeta: { [string]: any } = {}
    local lastResults: { [string]: { survived: boolean, score: number, note: string } } = {}
    local finishInfo: any = nil
    local finalRanking: { any } = {}
    local lobbyOwner: Player? = nil

    local function alivePlayers(): { Player }
        local list = {}
        if not session then
            return list
        end
        for p in pairs(entrants) do
            local st = session.players[p.UserId]
            if p.Parent == Players and st and st.alive then
                table.insert(list, p)
            end
        end
        table.sort(list, function(a, b)
            return a.UserId < b.UserId
        end)
        return list
    end

    local function move(p, x, y, z, front)
        local r = rootOf(p)
        if not r then
            return
        end
        local pos = Arena.ORIGIN + V(x, y, z)
        r.Anchored = true
        r.AssemblyLinearVelocity = Vector3.zero
        p.Character:PivotTo(CFrame.lookAt(pos, pos + V(0, 0, front and 1 or -1)))
    end
    local function seat(p)
        move(p, (slots[p] - 3.5) * 7, 6.35, 20, true)
    end
    local function toPlaza(p: Player)
        local r = rootOf(p)
        p:SetAttribute("EnCeredy", false)
        if not r then
            return
        end
        r.Anchored = false
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        local target = V(-48, 4.2, -23)
        p.Character:PivotTo(CFrame.lookAt(target, V(-20, 4.2, -23)))
    end

    local function snapshotFor(p: Player?): { [string]: any }
        local used = session and session.usedGames or {}
        local aliveList = session and Session.aliveIds(session) or {}
        local myAlive = p and session and session.players[p.UserId] and session.players[p.UserId].alive or false
        local payload: { [string]: any } = {
            phase = phase,
            deadline = deadline,
            round = session and session.round or 0,
            targetRounds = session and session.targetRounds or Games.TARGET_ROUNDS,
            currentGame = session and session.currentGame or nil,
            usedGames = used,
            aliveCount = #aliveList,
            pickerUserId = pickerUserId,
            myAlive = myAlive,
            meta = roundMeta,
            owner = lobbyOwner and lobbyOwner.UserId,
            slot = slots[chosen],
            pickerName = chosen and chosen.DisplayName,
            ranking = finalRanking,
            finish = finishInfo,
            results = lastResults,
            lobbyCount = 0,
        }
        if phase == "Lobby" then
            local c = 0
            for q in pairs(entrants) do
                if q.Parent == Players then
                    c += 1
                end
            end
            payload.lobbyCount = c
        end

        payload.forest = forestStatus[p]
        if phase == "Forest" and not myAlive then
            payload.watch = aliveList[1]
        end
        payload.saved = forestWon
        payload.mine = chosen and roundData[chosen] or {}
        return payload
    end
    local function broadcast()
        for p in pairs(entrants) do
            if p.Parent == Players then
                syncRemote:FireClient(p, snapshotFor(p))
            end
        end
    end

    local function closeMatch()
        Forest.stop(forest)
        forestStatus = {}
        forestWon = 0
        for p in pairs(entrants) do
            if p.Parent == Players then
                syncRemote:FireClient(p, { phase = "Idle" })
                toPlaza(p)
            end
        end
        entrants = {}
        slots = {}
        chosen = nil
        session = nil
        pickerUserId = nil
        roundData = {}
        roundMeta = {}
        lastResults = {}
        finalRanking = {}
        finishInfo = nil
        lobbyOwner = nil
        phase = "Idle"
        deadline = 0
        prompt.Enabled = true
    end

    local function finish()
        phase = "Ranking"
        deadline = clock() + Games.RANKING_SECONDS
        finalRanking = Ranking.build(session)
        finishInfo = { winnerIds = {} }
        local best = finalRanking[1]
        local podium = {}
        for _, row in finalRanking do
            local p = Players:GetPlayerByUserId(row.userId)
            row.coins = 10 * row.roundsSurvived
            row.xp = 15 * row.roundsSurvived
            if p and entrants[p] then
                local win = row.alive
                    and row.roundsSurvived > 0
                    and row.roundsSurvived == best.roundsSurvived
                    and row.score == best.score
                row.win = win
                if row.roundsSurvived > 0 and awards.award(p, "Ceredy", win and "Campeon" or "Finalista") then
                    row.coins += win and 35 or 5
                    row.xp += win and 40 or 10
                end
                if win then
                    table.insert(finishInfo.winnerIds, row.userId)
                    table.insert(podium, p)
                    if progressApi then
                        pcall(progressApi.add, p, "ceredy_wins", 1)
                    end
                else
                    seat(p)
                end
            else
                row.left = true
            end
        end
        for i, p in podium do
            move(p, (i - (#podium + 1) / 2) * 5, 3.45, 4, true)
        end
        broadcast()
    end
    local function startForest()
        assert(Session.pickGame(session, "forest"))
        phase = "Forest"
        deadline = clock() + 40
        forestCount = 0
        forestWon = 0
        forestStatus = {}
        chosen = nil
        pickerUserId = nil
        roundData = {}
        roundMeta = {}
        lastResults = {}
        Forest.start(forest, arena.Ceredy)
        for p in entrants do
            local st = session.players[p.UserId]
            st.alive = true
            st.eliminatedRound = nil
            forestCount += 1
            local pos = Forest.spawnAt(slots[p])
            p.Character:PivotTo(CFrame.lookAt(pos, pos - V(0, 0, 1)))
            roam(p)
        end
        broadcast()
    end
    local function forestStep(now, dt)
        local runners = alivePlayers()
        local changed = false
        local info = Forest.step(forest, runners, rootOf, dt, deadline - now)
        local left = #runners
        for _, p in runners do
            local d = info[p]
            local prior = forestStatus[p]
            forestStatus[p] = d.seen and "seen" or d.hidden and "hidden" or "open"
            if prior ~= forestStatus[p] then
                changed = true
            end
            if d.caught and (forestCount == 1 or left > 1) then
                Session.recordOutcome(session, p.UserId, false, 0)
                changed = true
                left -= 1
                forestStatus[p] = "out"
                seat(p)
                roam(p)
            end
        end
        if now >= deadline or left == 0 or (forestCount > 1 and left == 1) then
            forestWon = left
            for _, p in alivePlayers() do
                Session.recordOutcome(session, p.UserId, true, 150)
                awards.award(p, "Ceredy", "Duelo")
                if progressApi then
                    pcall(progressApi.add, p, "ceredy_rounds", 1)
                end
                seat(p)
                roam(p)
            end
            Forest.stop(forest)
            phase = "ForestResult"
            deadline = now + 3
            changed = true
        end
        if changed then
            broadcast()
        end
    end
    local function startPickPhase()
        if session.round == 1 and not session.usedGames.forest then
            startForest()
            return
        end
        local alive = alivePlayers()
        local result = Ranking.checkFinish(session)
        if
            result.finished
            and (
                #alive ~= 1
                or session.players[alive[1].UserId].roundsSurvived > 0
                or #Session.remainingGames(session) == 0
            )
        then
            finish()
            return
        end
        local pool = {}
        local fewest = math.huge
        for _, p in alive do
            local n = session.players[p.UserId].roundsSurvived
            if n < fewest then
                fewest = n
                pool = {}
            end
            if n == fewest then
                table.insert(pool, p)
            end
        end
        for p in entrants do
            seat(p)
        end
        chosen = pool[rng:NextInteger(1, #pool)]
        pickerUserId = chosen.UserId
        roundData = {}
        roundMeta = {}
        lastResults = {}
        phase = "Draw"
        deadline = clock() + 3.5
        broadcast()
    end
    local function startGame(gameId: string)
        if not session or not Session.pickGame(session, gameId) then
            return
        end
        local def = Games.BY_ID[gameId]
        roundData = {}
        roundMeta = {}
        lastResults = {}

        move(chosen, 0, 3.45, 1, false)
        roundData[chosen] = {}
        secret = nil
        if gameId == "rps" then
            secret = rng:NextInteger(1, 3)
            roundMeta.discard = (secret + rng:NextInteger(0, 1)) % 3 + 1
        elseif gameId == "dice" then
            local a, b = rng:NextInteger(1, 6), rng:NextInteger(1, 6)
            roundData[chosen] = {
                mine = { a, b },
                sum = a + b,
                ceredySum = rng:NextInteger(1, 6) + rng:NextInteger(1, 6),
            }
        elseif gameId == "riddle" then
            local idx = rng:NextInteger(1, #Games.RIDDLES)
            local rd = Games.RIDDLES[idx]
            roundMeta.question = rd.q
            roundMeta.options = rd.options
            secret = rd.answer
        elseif gameId == "blink" then
            roundMeta.targetPulses = 3
            roundMeta.pulseState = "WAIT"
            roundMeta.nextFlip = clock() + 1.2
            roundMeta.window = 0
        elseif gameId == "race" then
            roundMeta.targetSteps = 18
            roundMeta.ceredyProgress = 0
            roundMeta.ceredyRate = 1.85 + session.round * 0.1
            roundData[chosen] = { steps = 0 }
            move(chosen, 0, 3.45, 7, false)
        elseif gameId == "ttt" then
            roundData[chosen] = { board = { "", "", "", "", "", "", "", "", "" } }
        end
        phase = "Play"
        deadline = clock() + def.duration
        broadcast()
    end

    local function resolveRound()
        if not session then
            return
        end
        local gid = session.currentGame

        local alive = { chosen }
        lastResults = {}

        for _, p in ipairs(alive) do
            local d = roundData[p] or {}
            local survived = false
            local score = 0
            local note = "No llegaste a responder."

            if gid == "rps" then
                if d.choice then
                    local c = secret
                    local labels = { "Piedra", "Papel", "Tijera" }
                    local win = (d.choice == 1 and c == 3) or (d.choice == 2 and c == 1) or (d.choice == 3 and c == 2)
                    local draw = d.choice == c
                    survived = win or draw
                    score = win and 120 or (draw and 75 or 20)
                    note = `Jugada: {labels[d.choice]} • Ceredy: {labels[c]}`
                end
            elseif gid == "blink" then
                if d.failed then
                    survived = false
                    score = (d.pulses or 0) * 10
                    note = "¡Parpadeaste en ROJO!"
                elseif (d.pulses or 0) >= (roundMeta.targetPulses or 5) then
                    survived = true
                    score = 100 + (d.pulses or 0) * 12
                    note = `¡Sostuviste la mirada! ({d.pulses}/{roundMeta.targetPulses})`
                else
                    survived = false
                    score = (d.pulses or 0) * 10
                    note = `Faltó mirada ({d.pulses or 0}/{roundMeta.targetPulses})`
                end
            elseif gid == "dice" then
                if d.locked then
                    survived = d.sum >= d.ceredySum
                    score = d.sum * 12 + (not d.risky and survived and 20 or 0)
                    note = `Jugada: {d.sum} vs Ceredy: {d.ceredySum}`
                end
            elseif gid == "riddle" then
                if d.answer then
                    survived = d.answer == secret
                    score = survived and 130 or 20
                    note = survived and "¡Respuesta correcta!" or "Respuesta incorrecta."
                end
            elseif gid == "ttt" then
                local outcome = d.outcome or "timeout"
                survived = outcome == "win" or outcome == "draw"
                score = outcome == "win" and 150 or (outcome == "draw" and 90 or 20)
                note = outcome == "win" and "¡Ganaste 3 en línea!"
                    or (outcome == "draw" and "¡Empate justo!" or "Ceredy ganó la partida.")
            elseif gid == "race" then
                survived = d.finished == true
                local steps = d.steps or 0
                score = survived and (120 + math.max(0, math.floor((deadline - clock()) * 8))) or steps * 4
                note = survived and "¡Cruzaste la meta!" or `Te quedaste en {steps}/{roundMeta.targetSteps}`
            end

            Session.recordOutcome(session, p.UserId, survived, score)
            lastResults[tostring(p.UserId)] = { survived = survived, score = score, note = note }

            if survived then
                awards.award(p, "Ceredy", "Duelo")
                if progressApi then
                    pcall(progressApi.add, p, "ceredy_rounds", 1)
                end
            end
        end
        phase = "Result"
        deadline = clock() + Games.RESULT_SECONDS
        broadcast()
    end
    local function beginMatch()
        local list = {}
        local validPlayers = {}
        for p in pairs(entrants) do
            if p.Parent == Players and rootOf(p) then
                table.insert(list, { userId = p.UserId, name = p.DisplayName })
                table.insert(validPlayers, p)
            end
        end
        if #list == 0 then
            closeMatch()
            return
        end
        prompt.Enabled = false
        local ids = table.clone(Games.IDS)
        table.insert(ids, "forest")
        session = Session.new(ids, Games.TARGET_ROUNDS, list)
        finalRanking = {}
        finishInfo = nil

        for i, p in validPlayers do
            slots[p] = i
            seat(p)
        end
        startPickPhase()
    end
    local function joinLobby(p)
        local r = rootOf(p)
        if
            not r
            or not p:GetAttribute("Activo")
            or not p:GetAttribute("Perfil")
            or entrants[p]
            or p:GetAttribute("EnPuerta")
            or (purpleDoor.Position - r.Position).Magnitude > 12
        then
            return
        end
        if phase == "Idle" then
            phase = "Lobby"
            deadline = clock() + Games.LOBBY_SECONDS
            lobbyOwner = p
        end
        if phase ~= "Lobby" then
            return
        end
        local busy = {}
        for _, i in slots do
            busy[i] = true
        end
        for i = 1, 6 do
            if not busy[i] then
                entrants[p] = true
                slots[p] = i
                p:SetAttribute("EnCeredy", true)
                seat(p)
                roam(p)
                broadcast()
                break
            end
        end
    end
    prompt.Triggered:Connect(joinLobby)
    local function leave(p)
        if not entrants[p] then
            return
        end
        entrants[p] = nil
        slots[p] = nil
        if lobbyOwner == p then
            lobbyOwner = next(entrants)
        end
        if session and session.players[p.UserId] then
            session.players[p.UserId].alive = false
        end
        if p.Parent == Players then
            toPlaza(p)
            syncRemote:FireClient(p, { phase = "Idle" })
        end
        if not next(entrants) then
            closeMatch()
        elseif session and phase ~= "Forest" and phase ~= "Ranking" and (chosen == p or #alivePlayers() == 0) then
            startPickPhase()
        else
            broadcast()
        end
    end
    Players.PlayerRemoving:Connect(leave)
    actionRemote.OnServerEvent:Connect(function(p, act, arg)
        if act == "Leave" then
            leave(p)
            return
        end
        if clock() >= deadline then
            return
        end
        if act == "StartNow" and phase == "Lobby" and p == lobbyOwner then
            beginMatch()
            return
        end
        if not entrants[p] or not session or p ~= chosen then
            return
        end
        local st = session.players[p.UserId]
        if not st or not st.alive then
            return
        end

        if phase == "Pick" and act == "PickGame" and p.UserId == pickerUserId and type(arg) == "string" then
            if not session.usedGames[arg] and Games.BY_ID[arg] then
                startGame(arg)
            end
            return
        end

        if phase ~= "Play" or p ~= chosen then
            return
        end
        local gid = session.currentGame
        local d = roundData[p]
        if d.sent and clock() - d.sent < 0.085 then
            return
        end
        d.sent = clock()
        if gid == "rps" and act == "Move" and not d.choice and VoteMath.validChoice(arg, 3) then
            d.choice = arg
        elseif gid == "blink" and act == "Pulse" and not d.failed then
            if roundMeta.pulseState == "RED" then
                d.failed = true
            elseif roundMeta.pulseState == "GREEN" and d.window ~= roundMeta.window then
                d.window = roundMeta.window
                d.pulses = (d.pulses or 0) + 1
            else
                return
            end
        elseif gid == "dice" and act == "Roll" and not d.locked then
            if arg == true then
                local i = d.mine[1] < d.mine[2] and 1 or 2
                d.mine[i] = rng:NextInteger(1, 6)
                d.sum = d.mine[1] + d.mine[2]
                d.risky = true
            end
            d.locked = true
        elseif gid == "riddle" and act == "Answer" and not d.answer then
            if VoteMath.validChoice(arg, 4) then
                d.answer = arg
            end
        elseif gid == "ttt" and act == "Cell" and not d.outcome and VoteMath.validChoice(arg, 9) then
            if d.board[arg] == "" then
                d.board[arg] = "X"
                local w = winnerTTT(d.board)
                if w == "X" then
                    d.outcome = "win"
                elseif w == "draw" then
                    d.outcome = "draw"
                else
                    local ai = ceredyPickTTT(d.board, rng)
                    if ai then
                        d.board[ai] = "O"
                        local w2 = winnerTTT(d.board)
                        if w2 == "O" then
                            d.outcome = "lose"
                        elseif w2 == "draw" then
                            d.outcome = "draw"
                        end
                    end
                end
            end
        elseif
            gid == "race"
            and act == "Step"
            and not d.finished
            and arg == 1 + d.steps % 2
            and (clock() - deadline + Games.BY_ID.race.duration) * roundMeta.ceredyRate < 18
        then
            d.steps += 1
            move(p, 0, 3.45, 7 - d.steps * 0.83, false)
            d.finished = d.steps >= 18
        else
            return
        end
        broadcast()
    end)
    -- Main heartbeat loop (clean, bounded cadence)
    local accum = 0
    Run.Heartbeat:Connect(function(dt)
        if phase == "Idle" then
            return
        end
        accum += dt
        if accum < (phase == "Forest" and 0.09 or 0.2) then
            return
        end

        local step = math.min(0.4, accum)
        accum = 0
        local now = clock()

        for p in entrants do
            if not rootOf(p) then
                leave(p)
                return
            end
            local r = rootOf(p)
            if phase == "Forest" and session.players[p.UserId].alive then
                local at = r.Position - V(0, 2, 1140)
                if math.abs(at.X) > 58 or math.abs(at.Z) > 58 or at.Y < -2 or at.Y > 20 then
                    p.Character:PivotTo(CFrame.new(Forest.spawnAt(slots[p])))
                end
            elseif not r.Anchored then
                if math.abs(r.Position.X) > 23 or math.abs(r.Position.Z - 970) > 6 or r.Position.Y < 4 then
                    seat(p)
                    roam(p)
                end
            end
        end
        if phase == "Forest" then
            forestStep(now, step)
            return
        end
        if phase == "ForestResult" then
            if now >= deadline then
                startPickPhase()
            end
            return
        end
        if phase == "Draw" and now >= deadline then
            for p in entrants do
                if p ~= chosen then
                    roam(p)
                end
            end
            phase = "Pick"
            deadline = now + Games.PICK_SECONDS
            broadcast()
        elseif phase == "Lobby" then
            if now >= deadline then
                beginMatch()
            end
        elseif phase == "Pick" then
            if now >= deadline and session then
                local rem = Session.remainingGames(session)
                local wild = table.find(rem, "forest")
                if wild then
                    table.remove(rem, wild)
                end
                if #rem > 0 then
                    startGame(rem[rng:NextInteger(1, #rem)])
                else
                    closeMatch()
                end
            end
        elseif phase == "Play" then
            local gid = session and session.currentGame
            local dirty = false

            if gid == "blink" and now >= roundMeta.nextFlip then
                if roundMeta.pulseState == "GREEN" then
                    roundMeta.pulseState = "RED"
                    roundMeta.nextFlip = now + rng:NextNumber(0.7, 1.4)
                else
                    roundMeta.window += 1
                    roundMeta.pulseState = "GREEN"
                    roundMeta.nextFlip = now + rng:NextNumber(1, 1.45)
                end
                dirty = true
            elseif gid == "race" then
                roundMeta.ceredyProgress = math.min(
                    roundMeta.targetSteps or 18,
                    (now - deadline + Games.BY_ID.race.duration) * roundMeta.ceredyRate
                )
                dirty = true
            end

            local alive = { chosen }
            local allDone = #alive > 0
            for _, p in ipairs(alive) do
                local d = roundData[p]
                local done = d ~= nil
                    and (
                        (gid == "rps" and d.choice ~= nil)
                        or (gid == "dice" and d.locked)
                        or (gid == "riddle" and d.answer ~= nil)
                        or (gid == "ttt" and d.outcome ~= nil)
                        or (gid == "blink" and (d.failed or (d.pulses or 0) >= (roundMeta.targetPulses or 5)))
                        or (gid == "race" and (d.finished or roundMeta.ceredyProgress >= 18))
                    )
                if not done then
                    allDone = false
                end
            end

            if allDone or now >= deadline then
                resolveRound()
            elseif dirty then
                broadcast()
            end
        elseif phase == "Result" then
            if now >= deadline then
                startPickPhase()
            end
        elseif phase == "Ranking" then
            if now >= deadline then
                closeMatch()
            end
        end
    end)

    return {
        arena = arena,
        joinLobby = joinLobby,
        prompt = prompt,
        net = net,
    }
end

return CeredyMatch
