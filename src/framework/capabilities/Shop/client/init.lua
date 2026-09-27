--!strict
-- Shop (client): draws the Upgrades tab from the state the server pushed. It never works out a
-- price or a balance: it asks, and it shows what came back.

local Shop = { Id = "Shop", Depends = { "Ui", "Feedback" } }
local DEFINITION = { Folder = "Shop", Events = { "State" }, Functions = { "Buy" } }

function Shop.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local feedback = ctx.get("Feedback")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local buyFunction = remotes.Buy :: RemoteFunction

    local state: any = nil

    local function rows(): { any }
        local list: { any } = {}
        local coins = state.Coins or 0
        for _, offer in ipairs(state.Offers) do
            local cost = offer.Cost
            local maxed = cost == nil
            table.insert(list, {
                Id = offer.Id,
                Label = offer.Name,
                Value = if maxed then `MAX · Lv {offer.MaxLevel}` else `Lv {offer.Level}/{offer.MaxLevel} · {cost}`,
                Action = "buy",
                -- The button is only live when the server would accept it, which the balance and the
                -- cost in this very payload decide. The server decides again when it is pressed.
                Enabled = not maxed and coins >= cost,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("shop", "UPGRADES", rows(), function(id: string)
            local ok, reason = buyFunction:InvokeServer(id)
            if not ok and reason then
                feedback.notify(reason)
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return { render = render }
end

return Shop
