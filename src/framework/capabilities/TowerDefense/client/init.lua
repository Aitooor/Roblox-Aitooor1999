--!strict
-- TowerDefense (client): renders the TOWERS tab in Ui with "buy" rows to place towers on the
-- next open pad.

local TowerDefense = { Id = "TowerDefense" }
local DEFINITION = { Folder = "TowerDefense", Events = { "State" }, Functions = { "Place" } }

function TowerDefense.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local placeFunction = remotes.Place :: RemoteFunction

    local state: any = nil

    local function rows(): { any }
        local list: { any } = {}
        local coins = state.Coins or 0
        local hasOpenPad = (state.OccupiedCount or 0) < (state.TotalPads or 0)
        for _, tower in ipairs(state.Towers or {}) do
            local cost = tower.Cost or 0
            table.insert(list, {
                Id = tower.Id,
                Label = tower.Name or tower.Id,
                Value = if hasOpenPad
                    then `Cost {cost} · Dmg {tower.Damage} · Rng {tower.Range}`
                    else "All pads full",
                Action = "buy",
                Enabled = hasOpenPad and coins >= cost,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("towers", "TOWERS", rows(), function(id: string)
            placeFunction:InvokeServer(id)
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return { render = render }
end

return TowerDefense
