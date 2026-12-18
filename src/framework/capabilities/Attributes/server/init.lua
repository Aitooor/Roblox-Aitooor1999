--!strict
-- Attributes (server): authoritative stat allocation and derived stat calculation.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Derive = require(ReplicatedStorage.Framework.Capability.Attributes.Derive)
local Points = require(ReplicatedStorage.Framework.Capability.Attributes.Points)
local Types = require(ReplicatedStorage.Framework.Capability.Attributes.Types)
local Store = require(script.Store)

local Attributes = { Id = "Attributes" }
local DEFINITION = { Folder = "Attributes", Events = { "State" }, Functions = { "Raise" } }

function Attributes.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent, raiseFn = remotes.State :: RemoteEvent, remotes.Raise :: RemoteFunction

    local sheets: { [Player]: Types.Sheet } = {}
    local bonusesByPlayer: { [Player]: { Types.Bonus } } = {}
    local modsByPlayer: { [Player]: Types.PassiveMod } = {}

    local function getSheet(player: Player): Types.Sheet
        local cached = sheets[player]
        if not cached then
            cached = Store.load(persistence, player)
            sheets[player] = cached
        end
        return cached
    end

    local function push(player: Player)
        local payload = Store.payload(getSheet(player), bonusesByPlayer[player], modsByPlayer[player])
        stateEvent:FireClient(player, payload)
    end

    raiseFn.OnServerInvoke = function(player: Player, index: any, steps: any): (boolean, string?)
        if type(index) ~= "number" or index < 1 or index > #Points.STAT_KEYS then
            return false, "invalid stat"
        end
        local count = if type(steps) == "number" and steps > 0 then math.floor(steps) else 1
        local sheet = getSheet(player)
        local gained, spent = Points.raise(sheet.Attr[index] or 1, sheet.Points, count)
        if gained <= 0 then
            return false, "not enough points"
        end
        sheet.Attr[index] = (sheet.Attr[index] or 1) + gained
        sheet.Points -= spent
        Store.save(persistence, player, sheet)
        push(player)
        return true, nil
    end

    local loadedConn = persistence.loaded:connect(function(player: Player)
        sheets[player] = Store.load(persistence, player)
        push(player)
    end)

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        sheets[player] = nil
        bonusesByPlayer[player] = nil
        modsByPlayer[player] = nil
    end)

    return {
        getSheet = getSheet,
        getDerived = function(player: Player): Types.Derived
            return Derive.calc(getSheet(player), bonusesByPlayer[player], modsByPlayer[player])
        end,
        grantPoints = function(player: Player, amount: number)
            local sheet = getSheet(player)
            sheet.Points = math.max(0, sheet.Points + amount)
            Store.save(persistence, player, sheet)
            push(player)
        end,
        setBonuses = function(player: Player, bonuses: { Types.Bonus })
            bonusesByPlayer[player] = bonuses
            push(player)
        end,
        setPassiveMod = function(player: Player, mod: Types.PassiveMod)
            modsByPlayer[player] = mod
            push(player)
        end,
        loadedConn = loadedConn,
        removingConn = removingConn,
    }
end

function Attributes.Destroy(_ctx: any, api: any)
    if api.loadedConn and api.loadedConn.disconnect then
        api.loadedConn:disconnect()
    end
    if api.removingConn then
        api.removingConn:Disconnect()
    end
end

return Attributes
