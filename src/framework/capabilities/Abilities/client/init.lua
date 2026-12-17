--!strict
-- Abilities (client): themed bottom-left compact skill bar (Shift/Q/E + touch buttons + cooldown overlay).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local Abilities = { Id = "Abilities" }
local DEFINITION = { Folder = "Abilities", Events = { "Cast", "State" }, Functions = {} }

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

type SlotView = {
    id: Cooldown.AbilityId,
    button: TextButton,
    overlay: Frame,
    cdLabel: TextLabel,
}

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

local function buildSkillBar(theme: Theme.Spec): (ScreenGui, { [Cooldown.AbilityId]: SlotView })
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "AbilitiesBar"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local container = Instance.new("Frame")
    container.Name = "SkillBar"
    container.AnchorPoint = Vector2.new(0, 1)
    container.Position = UDim2.new(0, 24, 1, -24)
    container.AutomaticSize = Enum.AutomaticSize.XY
    container.Size = UDim2.fromOffset(0, 56)
    container.BackgroundTransparency = 1
    container.Parent = gui

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, math.max(6, theme.Spacing))
    layout.Parent = container

    local font = fontEnum(theme.Font)
    local radius = if theme.Style == "Cyber" then 0 else math.max(4, theme.Corner)
    local slots: { [Cooldown.AbilityId]: SlotView } = {}

    for index, id in ipairs(Cooldown.ORDER) do
        local def = Cooldown.ABILITIES[id]

        local btn = Instance.new("TextButton")
        btn.Name = `Skill_{id}`
        btn.LayoutOrder = index
        btn.Size = UDim2.fromOffset(64, 56)
        btn.BackgroundColor3 = colour(theme.Surface)
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.Selectable = true
        btn.ClipsDescendants = true
        btn.Parent = container

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, radius)
        corner.Parent = btn

        if theme.StrokeThickness > 0 or theme.Style == "Cyber" or theme.Style == "Ornate" then
            local stroke = Instance.new("UIStroke")
            stroke.Color = colour(theme.Accent)
            stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
            stroke.Transparency = 0.2
            stroke.Parent = btn
        end

        local keyLabel = Instance.new("TextLabel")
        keyLabel.Name = "Key"
        keyLabel.Position = UDim2.fromOffset(4, 4)
        keyLabel.Size = UDim2.new(1, -8, 0, 14)
        keyLabel.BackgroundTransparency = 1
        keyLabel.Font = font
        keyLabel.TextSize = 11
        keyLabel.TextColor3 = colour(theme.Accent)
        keyLabel.TextXAlignment = Enum.TextXAlignment.Left
        keyLabel.Text = def.KeyHint
        keyLabel.Parent = btn

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "Name"
        nameLabel.Position = UDim2.fromOffset(4, 20)
        nameLabel.Size = UDim2.new(1, -8, 0, 28)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Font = font
        nameLabel.TextSize = 14
        nameLabel.TextColor3 = colour(theme.Text)
        nameLabel.Text = def.Label
        nameLabel.Parent = btn

        local overlay = Instance.new("Frame")
        overlay.Name = "CooldownOverlay"
        overlay.AnchorPoint = Vector2.new(0, 1)
        overlay.Position = UDim2.fromScale(0, 1)
        overlay.Size = UDim2.fromScale(1, 0)
        overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        overlay.BackgroundTransparency = 0.35
        overlay.BorderSizePixel = 0
        overlay.Visible = false
        overlay.ZIndex = 2
        overlay.Parent = btn

        local cdLabel = Instance.new("TextLabel")
        cdLabel.Name = "CooldownText"
        cdLabel.Size = UDim2.fromScale(1, 1)
        cdLabel.BackgroundTransparency = 1
        cdLabel.Font = font
        cdLabel.TextSize = 16
        cdLabel.TextColor3 = colour(theme.Text)
        cdLabel.Text = ""
        cdLabel.Visible = false
        cdLabel.ZIndex = 3
        cdLabel.Parent = btn

        slots[id] = {
            id = id,
            button = btn,
            overlay = overlay,
            cdLabel = cdLabel,
        }
    end

    return gui, slots
end

function Abilities.Init(ctx: any): any
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local castEvent = remotes.Cast :: RemoteEvent
    local stateEvent = remotes.State :: RemoteEvent

    local gui, slots = buildSkillBar(theme)
    local tracker = Cooldown.new()
    local connections: { RBXScriptConnection } = {}

    local api = {
        gui = gui,
        slots = slots,
        tracker = tracker,
        connections = connections,
        running = true,
    }

    local function trigger(id: Cooldown.AbilityId)
        local now = os.clock()
        if not Cooldown.canCast(tracker, id, now) then
            return
        end
        Cooldown.recordCast(tracker, id, now)
        castEvent:FireServer(id)
    end

    for id, slot in pairs(slots) do
        table.insert(
            connections,
            slot.button.Activated:Connect(function()
                trigger(id)
            end)
        )
    end

    table.insert(
        connections,
        UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
            if gameProcessed then
                return
            end
            if input.KeyCode == Enum.KeyCode.LeftShift then
                trigger("Dash")
            elseif input.KeyCode == Enum.KeyCode.Q then
                trigger("Shockwave")
            elseif input.KeyCode == Enum.KeyCode.E then
                trigger("Heal")
            end
        end)
    )

    table.insert(
        connections,
        stateEvent.OnClientEvent:Connect(function(payload: any)
            if type(payload) ~= "table" or not Cooldown.isValid(payload.id) then
                return
            end
            local id = payload.id :: Cooldown.AbilityId
            local cd = if type(payload.cooldown) == "number" then payload.cooldown else Cooldown.duration(id)
            tracker.readyAt[id] = os.clock() + cd
        end)
    )

    table.insert(
        connections,
        RunService.RenderStepped:Connect(function()
            if not api.running then
                return
            end
            local now = os.clock()
            for id, slot in pairs(slots) do
                local rem = Cooldown.remaining(tracker, id, now)
                if rem > 0 then
                    local total = Cooldown.duration(id)
                    local ratio = if total > 0 then math.clamp(rem / total, 0, 1) else 0
                    slot.overlay.Visible = true
                    slot.overlay.Size = UDim2.fromScale(1, ratio)
                    slot.cdLabel.Visible = true
                    slot.cdLabel.Text = `{math.ceil(rem)}s`
                else
                    slot.overlay.Visible = false
                    slot.cdLabel.Visible = false
                end
            end
        end)
    )

    return api
end

function Abilities.Destroy(_ctx: any, api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.gui then
        api.gui:Destroy()
        api.gui = nil
    end
end

return Abilities
