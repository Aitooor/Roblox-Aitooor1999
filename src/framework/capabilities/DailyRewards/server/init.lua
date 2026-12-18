--!strict
-- DailyRewards (server): one claim a day, kept in the profile's counter namespace so
-- no schema field is needed. The day comes from the server's clock, so a player cannot
-- pick it.

local RewardService = require(script.RewardService)

local DailyRewards = { Id = "DailyRewards" }
local DEFINITION = { Folder = "DailyRewards", Events = { "State" }, Functions = { "Claim" } }

function DailyRewards.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local options, autoClaim = RewardService.resolveSettings(ctx.Config)

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimFunction = remotes.Claim :: RemoteFunction

    local service = RewardService.new({
        persistence = persistence,
        economy = economy,
        stateEvent = stateEvent,
        options = options,
    })

    -- Nothing is pushed until the profile is loaded, so the screen never shows a streak of zero
    -- that is about to become yesterday's.
    persistence.loaded:connect(function(player: Player)
        service.push(player)
    end)

    -- The claim travels through the same check as the automatic one: the remote is a door, not a
    -- decision, and the day comes from the server's clock either way.
    claimFunction.OnServerInvoke = function(player: Player): (boolean, string?, number)
        return service.claim(player)
    end

    return {
        status = service.status,
        claim = service.claim,
        push = service.push,
        autoClaim = autoClaim,
        connection = nil,
    }
end

function DailyRewards.Start(ctx: any, api: any)
    if not api.autoClaim then
        return
    end
    -- Claimed on join by default: a daily reward that needs a button nobody built is a
    -- reward nobody gets. A game with its own claim UI sets AutoClaim = false.
    local persistence = ctx.get("Persistence")
    api.connection = persistence.loaded:connect(function(player: Player)
        api.claim(player)
    end)
end

function DailyRewards.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
end

return DailyRewards
