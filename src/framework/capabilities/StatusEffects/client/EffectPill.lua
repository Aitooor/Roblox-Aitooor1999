--!strict
-- EffectPill: builds a single buff/debuff pill with icon, stack badge, and duration bar.

local EffectPill = {}

export type Widget = {
    frame: Frame,
    barFill: Frame,
    expiresAt: number,
    duration: number,
}

local BUFF_BORDER = Color3.fromRGB(80, 230, 140)
local DEBUFF_BORDER = Color3.fromRGB(255, 85, 75)

local function resolveColor(entry: any): Color3
    if type(entry.Color) == "table" and #entry.Color >= 3 then
        return Color3.fromRGB(entry.Color[1], entry.Color[2], entry.Color[3])
    end
    return if entry.Kind == "debuff" then DEBUFF_BORDER else BUFF_BORDER
end

function EffectPill.create(parent: Instance, entry: any, order: number, now: number): Widget
    local accent = resolveColor(entry)
    local pill = Instance.new("Frame")
    pill.Name, pill.LayoutOrder = `Pill_{entry.Id}`, order
    pill.Size, pill.BackgroundColor3, pill.BackgroundTransparency, pill.BorderSizePixel, pill.Parent =
        UDim2.fromOffset(52, 52), Color3.fromRGB(18, 20, 30), 0.1, 0, parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius, corner.Parent = UDim.new(0, 10), pill

    local stroke = Instance.new("UIStroke")
    stroke.Thickness, stroke.Color, stroke.Parent = 2, accent, pill

    local icon = Instance.new("TextLabel")
    icon.Size, icon.Position, icon.BackgroundTransparency = UDim2.new(1, -4, 0, 28), UDim2.fromOffset(2, 4), 1
    icon.Font, icon.TextSize, icon.TextColor3, icon.Parent = Enum.Font.GothamBlack, 14, accent, pill
    icon.Text = if type(entry.Icon) == "string" then entry.Icon else string.upper(string.sub(tostring(entry.Id), 1, 3))

    local stacks = if type(entry.Stacks) == "number" then entry.Stacks else 1
    if stacks > 1 then
        local badge = Instance.new("TextLabel")
        badge.Size, badge.Position = UDim2.fromOffset(22, 16), UDim2.new(1, -24, 0, 2)
        badge.BackgroundColor3, badge.Font, badge.TextSize = accent, Enum.Font.GothamBold, 11
        badge.TextColor3, badge.Text, badge.Parent = Color3.fromRGB(15, 18, 26), `x{stacks}`, pill
        local bc = Instance.new("UICorner")
        bc.CornerRadius, bc.Parent = UDim.new(0, 6), badge
    end

    local barBg = Instance.new("Frame")
    barBg.Size, barBg.Position = UDim2.new(1, -10, 0, 5), UDim2.new(0, 5, 1, -9)
    barBg.BackgroundColor3, barBg.BorderSizePixel, barBg.Parent = Color3.fromRGB(38, 42, 58), 0, pill

    local dur = if type(entry.Duration) == "number" and entry.Duration > 0 then entry.Duration else 1
    local rem = if type(entry.Remaining) == "number" then entry.Remaining else dur
    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.fromScale(math.clamp(rem / dur, 0, 1), 1)
    barFill.BackgroundColor3, barFill.BorderSizePixel, barFill.Parent = accent, 0, barBg

    return { frame = pill, barFill = barFill, expiresAt = now + rem, duration = dur }
end

return EffectPill
