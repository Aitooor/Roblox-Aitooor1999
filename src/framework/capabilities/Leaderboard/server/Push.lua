--!strict
-- Leaderboard Push: resolves display names once per user and sends top-N state to clients.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capability.Leaderboard.Board)

local TOP_ROWS = 10

local Push = {}

function Push.new(
    stateEvent: RemoteEvent,
    getTop: (count: number?) -> { Board.Entry },
    getPlace: (player: Player) -> number?
): (player: Player) -> ()
    -- A name is not a number, so it is looked up once per player and cached — looking it up on
    -- every refresh would be a web call per row per minute.
    local nameCache: { [string]: string } = {}

    local function nameOf(userId: string): string
        local remembered = nameCache[userId]
        if remembered then
            return remembered
        end
        local looked, name = pcall(function()
            return Players:GetNameFromUserIdAsync(tonumber(userId) or 0)
        end)
        local resolved = if looked and type(name) == "string" then name else "Player"
        nameCache[userId] = resolved
        return resolved
    end

    return function(player: Player)
        local mine = tostring(player.UserId)
        local entries: { any } = {}
        local present = false
        for _, entry in ipairs(getTop(TOP_ROWS)) do
            local yours = entry.UserId == mine
            present = present or yours
            table.insert(entries, {
                Place = entry.Place,
                Score = entry.Score,
                Name = if yours then player.Name else nameOf(entry.UserId),
                You = yours,
            })
        end
        -- The player's own place, but only when the page we hold does not already show it: a wrong
        -- place is worse than none, which is why `place` answers nil outside the page.
        local beyond = if present then nil else getPlace(player)
        stateEvent:FireClient(player, { Entries = entries, Mine = beyond })
    end
end

return Push
