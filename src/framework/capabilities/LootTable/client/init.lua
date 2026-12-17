--!strict
-- LootTable (client): registers the LOOT tab in Ui to open crates and inspect drop odds.

local LootTable = { Id = "LootTable" }
local DEFINITION = { Folder = "LootTable", Events = { "State" }, Functions = { "Open" } }
local OPEN_ID = "open_crate"

function LootTable.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local openFunction = remotes.Open :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local last = state.LastDrop
        local lastText = if type(last) == "table" then `Last: {last.Rarity} (+{last.Coins})` else "Ready"
        local list: { any } = {
            {
                Id = OPEN_ID,
                Label = "Open Loot Crate",
                Value = lastText,
                Action = "claim",
                Enabled = true,
            },
        }
        for _, tier in ipairs(state.Tiers or {}) do
            table.insert(list, {
                Id = `tier_{tier.Rarity}`,
                Label = tier.Rarity,
                Value = `{string.format("%.1f", tier.Percent)}% · +{tier.Coins} coins`,
                Action = "none",
                Enabled = false,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("loot", "LOOT", rows(), function(id: string)
            if id ~= OPEN_ID then
                return
            end
            local ok, result = openFunction:InvokeServer()
            if feedback and type(feedback.notify) == "function" and ok and type(result) == "table" then
                feedback.notify(`{result.Rarity} drop! +{result.Coins} coins`)
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function LootTable.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return LootTable
