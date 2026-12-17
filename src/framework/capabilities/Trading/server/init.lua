--!strict
-- Trading (server): server-authoritative 2-player coin trade sessions with atomic
-- coin swap via Economy.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Session = require(ReplicatedStorage.Framework.Capability.Trading.Session)

local Trading = { Id = "Trading" }
local DEFINITION = { Folder = "Trading", Events = { "State" }, Functions = { "Offer", "Confirm", "Cancel" } }

function Trading.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local offerFunction = remotes.Offer :: RemoteFunction
    local confirmFunction = remotes.Confirm :: RemoteFunction
    local cancelFunction = remotes.Cancel :: RemoteFunction

    local sessionsByPlayer: { [Player]: Session.State } = {}
    local nextId = 0

    local function viewFor(session: Session.State, viewer: Player, note: string?): any
        local isA = viewer == session.PlayerA
        local partner = if isA then session.PlayerB else session.PlayerA
        return {
            Id = session.Id,
            Status = session.Status,
            PartnerName = partner.Name,
            MyOffer = if isA then session.OfferA else session.OfferB,
            PartnerOffer = if isA then session.OfferB else session.OfferA,
            MyConfirmed = if isA then session.ConfirmedA else session.ConfirmedB,
            PartnerConfirmed = if isA then session.ConfirmedB else session.ConfirmedA,
            MyBalance = economy.get(viewer),
            Note = note,
        }
    end

    local function pushSession(session: Session.State, note: string?)
        local playerA = session.PlayerA :: Player
        local playerB = session.PlayerB :: Player
        if playerA:IsDescendantOf(Players) then
            stateEvent:FireClient(playerA, viewFor(session, playerA, note))
        end
        if playerB:IsDescendantOf(Players) then
            stateEvent:FireClient(playerB, viewFor(session, playerB, note))
        end
    end

    local function pushIdle(player: Player, note: string?)
        if not player:IsDescendantOf(Players) then
            return
        end
        stateEvent:FireClient(player, {
            Status = "idle",
            MyBalance = economy.get(player),
            Note = note,
        })
    end

    local function clearSession(session: Session.State)
        if sessionsByPlayer[session.PlayerA] == session then
            sessionsByPlayer[session.PlayerA] = nil
        end
        if sessionsByPlayer[session.PlayerB] == session then
            sessionsByPlayer[session.PlayerB] = nil
        end
    end

    local function startSession(playerA: Player, playerB: Player): (boolean, string?, Session.State?)
        if playerA == playerB then
            return false, "cannot trade with self", nil
        end
        if sessionsByPlayer[playerA] ~= nil or sessionsByPlayer[playerB] ~= nil then
            return false, "player already in a trade", nil
        end
        nextId += 1
        local session = Session.create(playerA, playerB, `trade_{nextId}`)
        sessionsByPlayer[playerA] = session
        sessionsByPlayer[playerB] = session
        pushSession(session, nil)
        return true, nil, session
    end

    local function setOffer(player: Player, amount: any): (boolean, string?)
        local session = sessionsByPlayer[player]
        if not session then
            return false, "no active trade"
        end
        if type(amount) ~= "number" or amount ~= amount or amount < 0 or amount % 1 ~= 0 then
            return false, "offer must be a non-negative whole number"
        end
        if economy.get(player) < amount then
            return false, "insufficient coins"
        end
        local ok, reason = Session.setOffer(session, player, amount)
        if not ok then
            return false, reason
        end
        pushSession(session, nil)
        return true, nil
    end

    local function confirm(player: Player): (boolean, string?)
        local session = sessionsByPlayer[player]
        if not session then
            return false, "no active trade"
        end
        local ok, reason = Session.confirm(session, player)
        if not ok then
            return false, reason
        end

        if session.ConfirmedA and session.ConfirmedB then
            local playerA = session.PlayerA :: Player
            local playerB = session.PlayerB :: Player
            local balA = economy.get(playerA)
            local balB = economy.get(playerB)
            local result = Session.execute(session, balA, balB)
            if not result.Ok then
                session.ConfirmedA = false
                session.ConfirmedB = false
                pushSession(session, result.Reason)
                return false, result.Reason
            end

            if result.DeltaA ~= 0 then
                economy.add(playerA, result.DeltaA, "trade")
            end
            if result.DeltaB ~= 0 then
                economy.add(playerB, result.DeltaB, "trade")
            end
            clearSession(session)
            pushSession(session, "Trade completed")
            return true, nil
        end

        pushSession(session, nil)
        return true, nil
    end

    local function cancel(player: Player): (boolean, string?)
        local session = sessionsByPlayer[player]
        if not session then
            return false, "no active trade"
        end
        local ok, reason = Session.cancel(session, player)
        if not ok then
            return false, reason
        end
        clearSession(session)
        pushSession(session, "Trade cancelled")
        return true, nil
    end

    offerFunction.OnServerInvoke = function(player: Player, amount: any): (boolean, string?)
        return setOffer(player, amount)
    end

    confirmFunction.OnServerInvoke = function(player: Player): (boolean, string?)
        return confirm(player)
    end

    cancelFunction.OnServerInvoke = function(player: Player): (boolean, string?)
        return cancel(player)
    end

    local addedConn = Players.PlayerAdded:Connect(function(player: Player)
        pushIdle(player, nil)
    end)

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        local session = sessionsByPlayer[player]
        if session then
            Session.cancel(session, player)
            clearSession(session)
            pushSession(session, "Partner left")
        end
    end)

    return {
        start = startSession,
        offer = setOffer,
        confirm = confirm,
        cancel = cancel,
        getSession = function(player: Player): Session.State?
            return sessionsByPlayer[player]
        end,
        stop = function()
            addedConn:Disconnect()
            removingConn:Disconnect()
        end,
    }
end

function Trading.Destroy(_ctx: any, api: any)
    api.stop()
end

return Trading
