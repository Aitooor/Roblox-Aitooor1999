--!strict
-- StateSync: builds per-player trade snapshots and pushes updates to clients.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Session = require(ReplicatedStorage.Framework.Capability.Trading.Session)

local StateSync = {}

export type Controller = {
    pushSession: (session: Session.State, note: string?) -> (),
    pushIdle: (player: Player, note: string?) -> (),
}

local function viewFor(economy: any, session: Session.State, viewer: Player, note: string?): any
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

function StateSync.new(economy: any, stateEvent: RemoteEvent): Controller
    local function pushSession(session: Session.State, note: string?)
        local playerA = session.PlayerA :: Player
        local playerB = session.PlayerB :: Player
        if playerA:IsDescendantOf(Players) then
            stateEvent:FireClient(playerA, viewFor(economy, session, playerA, note))
        end
        if playerB:IsDescendantOf(Players) then
            stateEvent:FireClient(playerB, viewFor(economy, session, playerB, note))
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

    return {
        pushSession = pushSession,
        pushIdle = pushIdle,
    }
end

return StateSync
