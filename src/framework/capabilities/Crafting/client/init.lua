--!strict
-- Crafting (client): renders the CRAFT tab in Ui with buy-action recipe rows.

local Crafting = { Id = "Crafting" }
local DEFINITION = { Folder = "Crafting", Events = { "State" }, Functions = { "Craft" } }

function Crafting.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local craftFunction = remotes.Craft :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function describeRecipe(entry: any): string
        local parts: { string } = { `{entry.CostCoins} coins` }
        if type(entry.RewardItem) == "string" and entry.RewardItem ~= "" then
            table.insert(parts, `+{entry.RewardItem}`)
        end
        if type(entry.RewardCoins) == "number" and entry.RewardCoins > 0 then
            table.insert(parts, `+{entry.RewardCoins} coins`)
        end
        if not entry.Craftable and type(entry.Reason) == "string" and entry.Reason ~= "" then
            table.insert(parts, entry.Reason)
        end
        return table.concat(parts, " · ")
    end

    local function rows(): { any }
        local list: { any } = {}
        for _, entry in ipairs(state.Recipes or {}) do
            table.insert(list, {
                Id = entry.Id,
                Label = entry.Title,
                Value = describeRecipe(entry),
                Action = "buy",
                Enabled = entry.Craftable == true,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("craft", "CRAFT", rows(), function(id: string)
            local ok, reason = craftFunction:InvokeServer(id)
            if not ok and reason and feedback and type(feedback.notify) == "function" then
                feedback.notify(reason)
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

function Crafting.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Crafting
