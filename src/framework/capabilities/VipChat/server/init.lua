--!strict
-- VipChat (server): attaches overhead rank/prestige BillboardGui tags and updates them via Progress.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tags = require(ReplicatedStorage.Framework.Capability.VipChat.Tags)

local VipChat = { Id = "VipChat" }

local function applyTag(api: any, player: Player, label: TextLabel)
    local value = api.progress.get(player, api.config.Counter)
    local tag = Tags.resolve(value, api.config.Tiers)
    label.Text = tag.Label
    label.TextColor3 = Color3.fromRGB(tag.Color[1], tag.Color[2], tag.Color[3])
end

local function destroyBillboard(api: any, player: Player)
    local existing = api.billboards[player]
    if existing then
        existing:Destroy()
        api.billboards[player] = nil
    end
end

local function attachBillboard(api: any, player: Player, character: Model)
    destroyBillboard(api, player)

    local head = character:FindFirstChild("Head") or character:WaitForChild("Head", 5)
    if not head or not head:IsA("BasePart") then
        return
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "VipChatTag"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(140, 32)
    billboard.StudsOffset = Vector3.new(0, 2.4, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 80
    billboard.ResetOnSpawn = false

    local label = Instance.new("TextLabel")
    label.Name = "RankLabel"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = ""
    label.Parent = billboard

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = Color3.fromRGB(15, 18, 26)
    stroke.Transparency = 0.15
    stroke.Parent = label

    applyTag(api, player, label)
    billboard.Parent = head
    api.billboards[player] = billboard
end

local function unbindPlayer(api: any, player: Player)
    local conns = api.playerConnections[player]
    if conns then
        for _, conn in ipairs(conns) do
            conn:Disconnect()
        end
        api.playerConnections[player] = nil
    end
    destroyBillboard(api, player)
end

local function bindPlayer(api: any, player: Player)
    unbindPlayer(api, player)
    local conns: { RBXScriptConnection } = {}
    api.playerConnections[player] = conns

    table.insert(
        conns,
        player.CharacterAdded:Connect(function(character: Model)
            attachBillboard(api, player, character)
        end)
    )

    if player.Character then
        task.spawn(function()
            attachBillboard(api, player, player.Character :: Model)
        end)
    end
end

function VipChat.Init(ctx: any): any
    local progress = ctx.get("Progress")
    local config = Tags.resolveConfig(ctx.Config)

    return {
        progress = progress,
        config = config,
        billboards = {} :: { [Player]: BillboardGui },
        connections = {} :: { RBXScriptConnection },
        playerConnections = {} :: { [Player]: { RBXScriptConnection } },
    }
end

function VipChat.Start(_ctx: any, api: any)
    for _, player in ipairs(Players:GetPlayers()) do
        bindPlayer(api, player)
    end

    table.insert(
        api.connections,
        Players.PlayerAdded:Connect(function(player: Player)
            bindPlayer(api, player)
        end)
    )

    table.insert(
        api.connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            unbindPlayer(api, player)
        end)
    )

    if api.progress and api.progress.changed then
        table.insert(
            api.connections,
            api.progress.changed:connect(function(player: Player, counter: string)
                if counter ~= api.config.Counter then
                    return
                end
                local billboard = api.billboards[player]
                if not billboard then
                    return
                end
                local label = billboard:FindFirstChild("RankLabel")
                if label and label:IsA("TextLabel") then
                    applyTag(api, player, label)
                end
            end)
        )
    end
end

function VipChat.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}

    for player, _ in pairs(api.playerConnections) do
        unbindPlayer(api, player)
    end
    api.playerConnections = {}
end

return VipChat
