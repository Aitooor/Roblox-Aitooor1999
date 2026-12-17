--!strict
-- SpinWheel (server): enforces per-player spin cooldown via Persistence, picks a weighted
-- prize slice deterministically, and awards coins via Economy.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wheel = require(ReplicatedStorage.Framework.Capability.SpinWheel.Wheel)

local SpinWheel = { Id = "SpinWheel" }
local DEFINITION = { Folder = "SpinWheel", Events = { "State" }, Functions = { "Spin" } }

local LAST_SPIN_COUNTER = "spin_last_at"

function SpinWheel.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local spinFunction = remotes.Spin :: RemoteFunction

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.SpinWheel) == "table" then
        settings = ctx.Config.SpinWheel
    end

    local slices: { Wheel.Slice } = if type(settings.Slices) == "table" and #settings.Slices > 0
        then settings.Slices
        else Wheel.DefaultSlices
    local cooldown: number = if type(settings.Cooldown) == "number" and settings.Cooldown >= 0
        then settings.Cooldown
        else Wheel.DEFAULT_COOLDOWN

    local function lastSpinOf(player: Player): number?
        local stats = persistence.get(player).stats
        local value = stats[LAST_SPIN_COUNTER]
        if type(value) == "number" then
            return value
        end
        return nil
    end

    local function push(player: Player)
        local ready, remaining = Wheel.canSpin(lastSpinOf(player), os.time(), cooldown)
        stateEvent:FireClient(player, {
            Ready = ready,
            Remaining = remaining,
            Cooldown = cooldown,
        })
    end

    local function spinNow(player: Player): (boolean, string?, number)
        local now = os.time()
        local ready, remaining = Wheel.canSpin(lastSpinOf(player), now, cooldown)
        if not ready then
            push(player)
            return false, `wait {remaining}s`, 0
        end

        persistence.setCounter(player, LAST_SPIN_COUNTER, now)
        local slice = Wheel.pick(slices, math.random())
        economy.add(player, slice.Coins, "spin_wheel")
        push(player)
        return true, slice.Title, slice.Coins
    end

    local loadedConn = persistence.loaded:connect(function(player: Player)
        push(player)
    end)

    spinFunction.OnServerInvoke = function(player: Player): (boolean, string?, number)
        return spinNow(player)
    end

    return {
        spin = spinNow,
        push = push,
        loadedConn = loadedConn,
    }
end

function SpinWheel.Destroy(_ctx: any, api: any)
    if api.loadedConn then
        api.loadedConn:Disconnect()
        api.loadedConn = nil
    end
end

return SpinWheel
