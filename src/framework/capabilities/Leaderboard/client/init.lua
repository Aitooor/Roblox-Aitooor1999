--!strict
-- Leaderboard (client): draws the ranking the server read. It counts nothing and ranks nothing;
-- if the server did not send a place, the screen does not invent one.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Util = require(ReplicatedStorage.Framework.Core.Util)

local Leaderboard = { Id = "Leaderboard", Depends = { "Ui" } }
local DEFINITION = { Folder = "Leaderboard", Events = { "State" }, Functions = {} }

function Leaderboard.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local me = tostring(Players.LocalPlayer.UserId)

    local state: any = nil

    local function rows(): { any }
        local list: { any } = {}
        for _, entry in ipairs(state.Entries) do
            table.insert(list, {
                Id = `{entry.Place}-{entry.Name}`,
                Label = if entry.You then `{entry.Place}. {entry.Name} (you)` else `{entry.Place}. {entry.Name}`,
                Value = Util.formatNumber(entry.Score),
                Action = "none",
                Enabled = false,
            })
        end

        -- Outside the page we hold, the server sends the player's own place or nothing at all.
        if state.Mine ~= nil then
            table.insert(list, {
                Id = `mine-{me}`,
                Label = `{state.Mine}. you (off the top)`,
                Value = "",
                Action = "none",
                Enabled = false,
            })
        end
        if #list == 0 then
            table.insert(
                list,
                { Id = "empty", Label = "No scores yet — be the first", Value = "", Action = "none", Enabled = false }
            )
        end
        return list
    end

    local function render()
        if state then
            ui.render("ranking", "RANKING", rows(), function() end)
        end
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return { render = render }
end

return Leaderboard
