--!strict
-- Dialogue (client): renders the STORY tab in Ui with claim-action dialogue choices.

local Dialogue = { Id = "Dialogue", Depends = { "Ui" } }
local DEFINITION = { Folder = "Dialogue", Events = { "Show" }, Functions = { "Choose" } }

function Dialogue.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local showEvent = remotes.Show :: RemoteEvent
    local chooseFunc = remotes.Choose :: RemoteFunction
    local currentNode: any = nil

    local function rows(): { any }
        if type(currentNode) ~= "table" then
            return {
                {
                    Id = "ended",
                    Label = "Dialogue",
                    Value = "Conversation ended",
                    Action = "none",
                    Enabled = false,
                },
            }
        end
        local list: { any } = {
            {
                Id = "prompt",
                Label = tostring(currentNode.Speaker or "Speaker"),
                Value = tostring(currentNode.Text or ""),
                Action = "none",
                Enabled = false,
            },
        }
        for index, choice in ipairs(currentNode.Choices or {}) do
            table.insert(list, {
                Id = tostring(index),
                Label = tostring(choice.Label or "Continue"),
                Value = "Respond",
                Action = "claim",
                Enabled = true,
            })
        end
        return list
    end

    local function render()
        if ui and type(ui.render) == "function" then
            ui.render("story", "STORY", rows(), function(id: string)
                local optionIndex = tonumber(id)
                if optionIndex then
                    chooseFunc:InvokeServer(optionIndex)
                end
            end)
        end
    end

    local conn = showEvent.OnClientEvent:Connect(function(payload: any)
        if type(payload) == "table" then
            currentNode = payload.Node
        else
            currentNode = nil
        end
        render()
    end)

    return {
        connection = conn,
        render = render,
    }
end

function Dialogue.Destroy(_ctx: any, api: any)
    if type(api) == "table" and api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
end

return Dialogue
