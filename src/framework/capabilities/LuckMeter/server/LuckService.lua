--!strict
-- Server-side state management and broadcasting for LuckMeter.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Luck = require(ReplicatedStorage.Framework.Capability.LuckMeter.Luck)

local LuckService = {}

export type ServiceState = {
    config: Luck.Config,
    states: { [Player]: Luck.LuckState },
    surge: Luck.SurgeState?,
    changed: any,
    stateEvent: RemoteEvent,
    surgeEvent: RemoteEvent,
}

local function ensureState(svc: ServiceState, player: Player): Luck.LuckState
    local st = svc.states[player]
    if not st then
        st = Luck.createState()
        svc.states[player] = st
    end
    st.surge = svc.surge
    return st
end

function LuckService.getLuck(svc: ServiceState, player: Player): number
    local st = ensureState(svc, player)
    return Luck.total(st, svc.config, os.clock())
end

function LuckService.snapshotFor(svc: ServiceState, player: Player): Luck.Snapshot
    local st = ensureState(svc, player)
    return Luck.snapshot(st, svc.config, os.clock())
end

function LuckService.pushPlayer(svc: ServiceState, player: Player)
    local snap = LuckService.snapshotFor(svc, player)
    svc.stateEvent:FireClient(player, snap)
end

function LuckService.setSource(svc: ServiceState, player: Player, key: string, bonus: number, duration: number?)
    local now = os.clock()
    local expiresAt = if type(duration) == "number" and duration > 0 then now + duration else nil
    local st = ensureState(svc, player)
    Luck.setSource(st, key, bonus, expiresAt)
    local snap = Luck.snapshot(st, svc.config, now)
    svc.stateEvent:FireClient(player, snap)
    svc.changed:fire(player, snap.Total)
end

function LuckService.triggerSurge(svc: ServiceState, multiplier: number, duration: number, label: string?)
    local now = os.clock()
    if type(multiplier) ~= "number" or multiplier <= 1 or type(duration) ~= "number" or duration <= 0 then
        svc.surge = nil
    else
        svc.surge = { multiplier = multiplier, expiresAt = now + duration, label = label }
    end
    for _, player in ipairs(Players:GetPlayers()) do
        local st = ensureState(svc, player)
        local snap = Luck.snapshot(st, svc.config, now)
        svc.stateEvent:FireClient(player, snap)
        svc.changed:fire(player, snap.Total)
    end
    if svc.surge then
        svc.surgeEvent:FireAllClients({
            Multiplier = multiplier,
            Duration = duration,
            Label = label or svc.config.DefaultSurgeLabel,
        })
    end
end

function LuckService.tickAll(svc: ServiceState)
    local now = os.clock()
    local surgeExpired = svc.surge ~= nil and svc.surge.expiresAt <= now
    if surgeExpired then
        svc.surge = nil
    end
    for _, player in ipairs(Players:GetPlayers()) do
        local st = ensureState(svc, player)
        local _, changed = Luck.tick(st, now)
        if changed or surgeExpired or svc.surge ~= nil then
            local snap = Luck.snapshot(st, svc.config, now)
            svc.stateEvent:FireClient(player, snap)
            if changed or surgeExpired then
                svc.changed:fire(player, snap.Total)
            end
        end
    end
end

return LuckService
