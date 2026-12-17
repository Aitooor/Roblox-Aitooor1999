--!strict
-- Emotes (client): registers the EMOTES tab in Ui and plays procedural flourishes.

local TweenService = game:GetService("TweenService")

local Emotes = { Id = "Emotes", Depends = { "Ui" } }
local DEFINITION = { Folder = "Emotes", Events = { "State", "Play" }, Functions = { "Trigger" } }

local function playFlourish(player: Player, emoteId: string, duration: number?)
    local char = player.Character
    if not char then
        return
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if hum and (emoteId == "JumpJoy" or emoteId == "VictoryPose" or emoteId == "Wave") then
        hum.Jump = true
    end
    if root and root:IsA("BasePart") and (emoteId == "Spin" or emoteId == "VictoryPose") then
        local info = TweenInfo.new((duration or 0.8) * 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(root, info, { CFrame = root.CFrame * CFrame.Angles(0, math.pi, 0) }):Play()
    end
end

function Emotes.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent, playEvent = remotes.State :: RemoteEvent, remotes.Play :: RemoteEvent
    local triggerFn = remotes.Trigger :: RemoteFunction
    local state: any = nil
    local api: any = { feedback = nil }

    local function rows(): { any }
        local list: { any } = {}
        local coins = state.Coins or 0
        for _, emote in ipairs(state.Emotes or {}) do
            table.insert(list, {
                Id = emote.Id,
                Label = emote.Title,
                Value = if emote.Owned then "PLAY" else `{emote.Cost} coins`,
                Action = "buy",
                Enabled = emote.Owned or coins >= emote.Cost,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("emotes", "EMOTES", rows(), function(id: string)
            local ok, reason = triggerFn:InvokeServer(id)
            if not ok and reason and api.feedback and type(api.feedback.notify) == "function" then
                api.feedback.notify(reason)
            end
        end)
    end

    local stateConn = stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)
    local playConn = playEvent.OnClientEvent:Connect(function(target: Player, emoteId: string, duration: number?)
        playFlourish(target, emoteId, duration)
    end)

    api.cleanup = function()
        stateConn:Disconnect()
        playConn:Disconnect()
    end
    return api
end

function Emotes.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.feedback = feedback
    end
end

function Emotes.Destroy(_ctx: any, api: any)
    if api and type(api.cleanup) == "function" then
        api.cleanup()
    end
end

return Emotes
