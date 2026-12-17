--!strict
-- Inventory (client): renders the INVENTORY tab in Ui for equipping and unequipping items.

local Inventory = { Id = "Inventory", Depends = { "Ui" } }
local DEFINITION = { Folder = "Inventory", Events = { "State" }, Functions = { "Equip" } }

function Inventory.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local equipFunction = remotes.Equip :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        local stats = if type(state.Stats) == "table" then state.Stats else {}
        local atk = stats.Attack or 0
        local def = stats.Defense or 0
        local spd = stats.Speed or 0
        table.insert(list, {
            Id = "inv_stats",
            Label = "EQUIPPED STATS",
            Value = `ATK {atk} · DEF {def} · SPD {spd}`,
            Action = "none",
            Enabled = false,
        })

        local ownedCount = 0
        for _, item in ipairs(state.Items or {}) do
            if item.Owned then
                ownedCount += 1
                local countTag = if (item.Count or 1) > 1 then ` x{item.Count}` else ""
                local statusText = if item.Equipped then "EQUIPPED · UNEQUIP" else "OWNED · EQUIP"
                table.insert(list, {
                    Id = item.Id,
                    Label = `{item.Name}{countTag}`,
                    Value = `[{item.Rarity} {item.Slot}] {statusText}`,
                    Action = "claim",
                    Enabled = true,
                })
            end
        end

        if ownedCount == 0 then
            table.insert(list, {
                Id = "inv_empty",
                Label = "Bag is empty",
                Value = "Roll in GACHA to find gear!",
                Action = "none",
                Enabled = false,
            })
        end

        return list
    end

    local function itemById(id: string): any
        if not state then
            return nil
        end
        for _, item in ipairs(state.Items or {}) do
            if item.Id == id then
                return item
            end
        end
        return nil
    end

    local function render()
        if not state then
            return
        end
        ui.render("inventory", "INVENTORY", rows(), function(id: string)
            local item = itemById(id)
            if not item or not item.Owned then
                return
            end
            local action = if item.Equipped then "unequip" else "equip"
            local ok, reason = equipFunction:InvokeServer({ Action = action, Id = id })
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

function Inventory.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Inventory
