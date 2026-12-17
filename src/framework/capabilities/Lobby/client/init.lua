--!strict
-- Lobby (client): renders a compact themed Lobby status banner when waiting or counting down.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local Lobby = { Id = "Lobby" }
local DEFINITION = { Folder = "Lobby", Events = { "State", "Ready" }, Functions = {} }

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

local function buildBanner(theme: Theme.Spec): (ScreenGui, Frame, TextLabel, TextButton)
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "LobbyBanner"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local font = fontEnum(theme.Font)
    local radius = if theme.Style == "Cyber" then 0 else math.max(4, theme.Corner)

    local banner = Instance.new("Frame")
    banner.Name = "Banner"
    banner.AnchorPoint = Vector2.new(0.5, 0)
    banner.Position = UDim2.fromScale(0.5, 0.02)
    banner.Size = UDim2.fromOffset(380, 42)
    banner.BackgroundColor3 = colour(theme.Background)
    banner.BackgroundTransparency = 0.08
    banner.BorderSizePixel = 0
    banner.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = banner

    if theme.StrokeThickness > 0 or theme.Style == "Cyber" or theme.Style == "Ornate" then
        local stroke = Instance.new("UIStroke")
        stroke.Color = colour(theme.Accent)
        stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
        stroke.Transparency = 0.2
        stroke.Parent = banner
    end

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Position = UDim2.fromOffset(12, 0)
    statusLabel.Size = UDim2.fromOffset(252, 42)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = font
    statusLabel.TextSize = 14
    statusLabel.TextColor3 = colour(theme.Text)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Text = "LOBBY  WAITING FOR PLAYERS"
    statusLabel.Parent = banner

    local readyBtn = Instance.new("TextButton")
    readyBtn.Name = "ReadyButton"
    readyBtn.AnchorPoint = Vector2.new(1, 0.5)
    readyBtn.Position = UDim2.fromScale(0.97, 0.5)
    readyBtn.Size = UDim2.fromOffset(96, 28)
    readyBtn.BackgroundColor3 = colour(theme.Surface)
    readyBtn.BorderSizePixel = 0
    readyBtn.Font = font
    readyBtn.TextSize = 13
    readyBtn.TextColor3 = colour(theme.Accent)
    readyBtn.Text = "READY"
    readyBtn.Parent = banner

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, math.max(2, radius - 2))
    btnCorner.Parent = readyBtn

    return gui, banner, statusLabel, readyBtn
end

function Lobby.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local readyEvent = remotes.Ready :: RemoteEvent

    local theme = Theme.normalise(ctx.Config)
    local gui, banner, statusLabel, readyBtn = buildBanner(theme)
    local isReady = false
    local connections: { RBXScriptConnection } = {}

    table.insert(
        connections,
        readyBtn.Activated:Connect(function()
            readyEvent:FireServer(not isReady)
        end)
    )

    table.insert(
        connections,
        stateEvent.OnClientEvent:Connect(function(state: any)
            if type(state) ~= "table" then
                return
            end
            local phase = state.phase
            if phase == "InMatch" then
                banner.Visible = false
                return
            end
            banner.Visible = true
            isReady = state.ready == true

            local playerCount = if type(state.playerCount) == "number" then state.playerCount else 0
            local readyCount = if type(state.readyCount) == "number" then state.readyCount else 0
            local minPlayers = if type(state.minPlayers) == "number" then state.minPlayers else 2

            if phase == "Countdown" then
                local countdown = if type(state.countdown) == "number" then state.countdown else 0
                statusLabel.Text = `MATCH STARTING IN {countdown}s ({readyCount}/{playerCount})`
            else
                statusLabel.Text = `LOBBY  {readyCount}/{playerCount} READY (MIN {minPlayers})`
            end

            if isReady then
                readyBtn.Text = "UNREADY"
                readyBtn.BackgroundColor3 = colour(theme.Accent)
                readyBtn.TextColor3 = colour(theme.Background)
            else
                readyBtn.Text = "READY"
                readyBtn.BackgroundColor3 = colour(theme.Surface)
                readyBtn.TextColor3 = colour(theme.Accent)
            end
        end)
    )

    return {
        gui = gui,
        connections = connections,
    }
end

function Lobby.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.gui then
        api.gui:Destroy()
    end
end

return Lobby
