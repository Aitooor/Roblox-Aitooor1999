--!strict
-- Tutorial (client): displays a compact, non-intrusive themed onboarding objective pill
-- at top-left (below chat, Y=120) with a dismiss button, and cleans up on completion.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local Tutorial = { Id = "Tutorial" }
local DEFINITION = { Folder = "Tutorial", Events = { "State", "Advance", "Dismiss" }, Functions = {} }

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

type UiState = {
    gui: ScreenGui,
    pill: Frame,
    header: TextLabel,
    description: TextLabel,
    dismissBtn: TextButton,
    connections: { RBXScriptConnection },
    cleaned: boolean,
}

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

local function cleanup(uiState: UiState?)
    if not uiState or uiState.cleaned then
        return
    end
    uiState.cleaned = true
    for _, conn in ipairs(uiState.connections) do
        conn:Disconnect()
    end
    uiState.connections = {}
    uiState.gui:Destroy()
end

local function buildPill(theme: Theme.Spec): UiState
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    local gui = Instance.new("ScreenGui")
    gui.Name = "Tutorial"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 15
    gui.Parent = playerGui

    local pill = Instance.new("Frame")
    pill.Name = "ObjectivePill"
    pill.Position = UDim2.fromOffset(16, 120)
    pill.Size = UDim2.fromOffset(252, 62)
    pill.BackgroundColor3 = colour(theme.Background)
    pill.BackgroundTransparency = 0.08
    pill.BorderSizePixel = 0
    pill.Visible = false
    pill.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, if theme.Style == "Cyber" then 2 else math.max(6, theme.Corner))
    corner.Parent = pill

    local stroke = Instance.new("UIStroke")
    stroke.Color = colour(theme.Accent)
    stroke.Thickness = math.max(1, theme.StrokeThickness)
    stroke.Transparency = 0.2
    stroke.Parent = pill

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.PaddingTop = UDim.new(0, 7)
    padding.PaddingBottom = UDim.new(0, 7)
    padding.Parent = pill

    local header = Instance.new("TextLabel")
    header.Name = "StepHeader"
    header.Size = UDim2.fromOffset(200, 20)
    header.Position = UDim2.fromOffset(0, 0)
    header.BackgroundTransparency = 1
    header.Font = fontEnum(theme.Font)
    header.TextSize = 13
    header.TextColor3 = colour(theme.Accent)
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.TextTruncate = Enum.TextTruncate.AtEnd
    header.Text = ""
    header.Parent = pill

    local description = Instance.new("TextLabel")
    description.Name = "StepDescription"
    description.Size = UDim2.fromOffset(232, 26)
    description.Position = UDim2.fromOffset(0, 22)
    description.BackgroundTransparency = 1
    description.Font = fontEnum(theme.Font)
    description.TextSize = 12
    description.TextColor3 = colour(theme.Text)
    description.TextXAlignment = Enum.TextXAlignment.Left
    description.TextYAlignment = Enum.TextYAlignment.Top
    description.TextWrapped = true
    description.Text = ""
    description.Parent = pill

    local dismissBtn = Instance.new("TextButton")
    dismissBtn.Name = "DismissButton"
    dismissBtn.Size = UDim2.fromOffset(22, 22)
    dismissBtn.Position = UDim2.fromOffset(210, -2)
    dismissBtn.BackgroundColor3 = colour(theme.Surface)
    dismissBtn.BorderSizePixel = 0
    dismissBtn.Font = fontEnum(theme.Font)
    dismissBtn.TextSize = 12
    dismissBtn.TextColor3 = colour(theme.Muted)
    dismissBtn.Text = "X"
    dismissBtn.Parent = pill

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = dismissBtn

    return {
        gui = gui,
        pill = pill,
        header = header,
        description = description,
        dismissBtn = dismissBtn,
        connections = {},
        cleaned = false,
    }
end

function Tutorial.Init(ctx: any): any
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local dismissEvent = remotes.Dismiss :: RemoteEvent

    local uiState: UiState? = buildPill(theme)

    if uiState then
        local dismissConn = uiState.dismissBtn.Activated:Connect(function()
            dismissEvent:FireServer()
            cleanup(uiState)
            uiState = nil
        end)
        table.insert(uiState.connections, dismissConn)

        local stateConn = stateEvent.OnClientEvent:Connect(function(payload: any)
            if not uiState or uiState.cleaned or type(payload) ~= "table" then
                return
            end
            if payload.Completed == true or payload.Dismissed == true then
                cleanup(uiState)
                uiState = nil
                return
            end
            local index = tonumber(payload.StepIndex) or 1
            local total = tonumber(payload.Total) or 1
            local title = if type(payload.Title) == "string" then payload.Title else "Objective"
            local desc = if type(payload.Description) == "string" then payload.Description else ""
            uiState.header.Text = `STEP {index}/{total} · {title}`
            uiState.description.Text = desc
            uiState.pill.Visible = true
        end)
        table.insert(uiState.connections, stateConn)
    end

    return {
        destroy = function()
            cleanup(uiState)
            uiState = nil
        end,
    }
end

function Tutorial.Destroy(_ctx: any, api: any)
    if type(api) == "table" and type(api.destroy) == "function" then
        api.destroy()
    end
end

return Tutorial
