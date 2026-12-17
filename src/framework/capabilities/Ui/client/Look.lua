--!strict
-- Look: the pure theme turned into Roblox colours, fonts, strokes and rounded surfaces.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local BASE_VIEWPORT = 900

local Look = { ORNATE_GOLD = Color3.fromRGB(218, 178, 84) }

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

function Look.colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function darken(channels: Theme.Channel, factor: number): Color3
    return Color3.fromRGB(
        math.floor(channels[1] * factor),
        math.floor(channels[2] * factor),
        math.floor(channels[3] * factor)
    )
end

local function resolvedRadius(theme: Theme.Spec, radius: number?): number
    if theme.Style == "Cyber" then
        return 0
    end
    return math.max(0, radius or theme.Corner)
end

local function addStroke(instance: Instance, theme: Theme.Spec, color: Color3, transparency: number?)
    if theme.StrokeThickness <= 0 and theme.Style ~= "Cyber" and theme.Style ~= "Ornate" then
        return
    end
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
    stroke.Transparency = transparency or 0.25
    stroke.Parent = instance
end

function Look.style(instance: Instance, theme: Theme.Spec, surface: Theme.Channel, radius: number?)
    local frame = instance :: any
    frame.BackgroundColor3 = Look.colour(surface)
    frame.BackgroundTransparency = 0
    frame.BorderSizePixel = 0

    local r = resolvedRadius(theme, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, r)
    corner.Parent = instance

    if theme.Style == "Chunky" then
        local lip = Instance.new("Frame")
        lip.Name = "BottomLip"
        lip.AnchorPoint = Vector2.new(0, 1)
        lip.Position = UDim2.fromScale(0, 1)
        lip.Size = UDim2.new(1, 0, 0, 4)
        lip.BackgroundColor3 = darken(surface, 0.62)
        lip.BorderSizePixel = 0
        lip.ZIndex = 0
        lip.Parent = instance
        if r > 0 then
            local lipCorner = Instance.new("UICorner")
            lipCorner.CornerRadius = UDim.new(0, math.min(r, 4))
            lipCorner.Parent = lip
        end
    elseif theme.Style == "Cyber" then
        addStroke(instance, theme, Look.colour(theme.Accent), 0.15)
    elseif theme.Style == "Ornate" then
        addStroke(instance, theme, Look.ORNATE_GOLD, 0.2)
    end
end

function Look.text(instance: TextLabel | TextButton, size: number, tone: Theme.Channel, fontName: Theme.FontName)
    instance.Font = FONT_MAP[fontName] or Enum.Font.GothamBold
    instance.TextSize = size
    instance.TextColor3 = Look.colour(tone)
    instance.BackgroundTransparency = 1
    instance.TextXAlignment = Enum.TextXAlignment.Left
end

-- A device that is not 900 points tall still gets readable, tappable controls: the whole screen is
-- scaled, and the scale never goes below one so a touch target stays at least 44 points.
function Look.scaleFor(viewport: Vector2): number
    return math.clamp(viewport.Y / BASE_VIEWPORT, 1, 1.5)
end

return Look
