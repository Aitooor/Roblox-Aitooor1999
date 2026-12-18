--!strict
-- VipChat/server/Billboard: creates, updates, and destroys overhead rank BillboardGuis.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tags = require(ReplicatedStorage.Framework.Capability.VipChat.Tags)

local Billboard = {}

function Billboard.applyTag(api: any, player: Player, label: TextLabel)
    local value = api.progress.get(player, api.config.Counter)
    local tag = Tags.resolve(value, api.config.Tiers)
    label.Text = tag.Label
    label.TextColor3 = Color3.fromRGB(tag.Color[1], tag.Color[2], tag.Color[3])
end

function Billboard.destroy(api: any, player: Player)
    local existing = api.billboards[player]
    if existing then
        existing:Destroy()
        api.billboards[player] = nil
    end
end

function Billboard.attach(api: any, player: Player, character: Model)
    Billboard.destroy(api, player)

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

    Billboard.applyTag(api, player, label)
    billboard.Parent = head
    api.billboards[player] = billboard
end

function Billboard.refresh(api: any, player: Player)
    local billboard = api.billboards[player]
    if not billboard then
        return
    end
    local label = billboard:FindFirstChild("RankLabel")
    if label and label:IsA("TextLabel") then
        Billboard.applyTag(api, player, label)
    end
end

return Billboard
