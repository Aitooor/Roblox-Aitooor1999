--!strict
-- Pet Sim 99 style compact vertical left rail with 4 glossy arcade square buttons.

local UiIcons = require(script.Parent.UiIcons)
local UiTheme = require(script.Parent.UiTheme)

local HudBar = {}

local function makeTile(parent: Instance, id: string, caption: string, color: Color3, order: number)
    local btn = Instance.new("TextButton")
    btn.Name, btn.LayoutOrder, btn.Text, btn.AutoButtonColor = id, order, "", false
    btn.Size, btn.BackgroundColor3, btn.Parent = UDim2.fromOffset(66, 66), color, parent
    UiTheme.corner(btn, 14)
    UiTheme.stroke(btn, Color3.new(1, 1, 1), 2.5)
    UiTheme.gloss(btn, color)
    UiIcons.tileIcon(btn, id, UDim2.fromOffset(48, 48), UDim2.new(0.5, -24, 0, 1))
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position = UDim2.new(1, -6, 0, 16), UDim2.new(0, 3, 1, -18)
    lbl.BackgroundTransparency, lbl.Font, lbl.TextScaled = 1, Enum.Font.GothamBlack, true
    lbl.TextColor3, lbl.TextStrokeTransparency, lbl.ZIndex = UiTheme.TEXT, 0.2, 3
    lbl.TextStrokeColor3, lbl.Text, lbl.Parent = Color3.fromRGB(16, 18, 34), string.upper(caption), btn
    local capLimit = Instance.new("UITextSizeConstraint")
    capLimit.MaxTextSize, capLimit.Parent = 11, lbl
    local dot = Instance.new("Frame")
    dot.Size, dot.AnchorPoint = UDim2.fromOffset(13, 13), Vector2.new(1, 0)
    dot.Position, dot.BackgroundColor3 = UDim2.new(1, -4, 0, 4), UiTheme.GOLD
    dot.BorderSizePixel, dot.Visible, dot.ZIndex, dot.Parent = 0, false, 4, btn
    UiTheme.corner(dot, 99)
    UiTheme.stroke(dot, Color3.fromRGB(24, 16, 48), 1.5)
    UiTheme.feedback(btn)
    return btn, dot
end

function HudBar.build(gui: ScreenGui, t: (string) -> string, onOpen: (string) -> ())
    local rail = Instance.new("Frame")
    rail.Name, rail.AnchorPoint = "EggTabs", Vector2.new(0, 0.5)
    rail.BackgroundTransparency, rail.Parent = 1, gui
    local rgb = Color3.fromRGB
    local tabs = {
        { id = "pets", label = "PETS", color = rgb(52, 168, 255) },
        { id = "avatars", label = t("avatars"), color = rgb(232, 72, 164) },
        { id = "book", label = t("collection"), color = rgb(138, 78, 228) },
        { id = "store", label = t("store"), color = rgb(242, 178, 34) },
    }
    local layout = Instance.new("UIGridLayout")
    layout.CellSize, layout.CellPadding = UDim2.fromOffset(66, 66), UDim2.fromOffset(10, 10)
    layout.SortOrder, layout.FillDirection = Enum.SortOrder.LayoutOrder, Enum.FillDirection.Horizontal
    layout.Parent = rail

    local badges = {}
    local labels: { { lbl: TextLabel, key: string? } } = {}
    for i, item in ipairs(tabs) do
        local btn, dot = makeTile(rail, item.id, item.label, item.color, i)
        local lbl = btn:FindFirstChildWhichIsA("TextLabel")
        if lbl then
            table.insert(
                labels,
                {
                    lbl = lbl,
                    key = if item.id == "pets" then nil elseif item.id == "book" then "collection" else item.id,
                }
            )
        end
        btn.Activated:Connect(function()
            onOpen(item.id)
        end)
        badges[item.id] = dot
    end
    local function arrange()
        local compact = gui:GetAttribute("CompactHud") == true
        layout.FillDirectionMaxCells = if compact then 2 else 1
        rail.Position = if gui:GetAttribute("TopHudRails")
            then UDim2.fromOffset(14, 106)
            else UDim2.new(0, 14, if compact then 0.49 else 0.55, 0)
        rail.Size = if compact then UDim2.fromOffset(142, 142) else UDim2.fromOffset(72, 302)
    end
    arrange()
    local connection = gui:GetAttributeChangedSignal("CompactHud"):Connect(arrange)
    local rails = gui:GetAttributeChangedSignal("TopHudRails"):Connect(arrange)
    rail.Destroying:Connect(function()
        connection:Disconnect()
        rails:Disconnect()
    end)
    return {
        refresh = function()
            for _, entry in labels do
                entry.lbl.Text = string.upper(if entry.key then t(entry.key) else "PETS")
            end
        end,
        setBadges = function(flags: { [string]: boolean })
            for id, dot in pairs(badges) do
                dot.Visible = flags[id] == true
            end
        end,
    }
end

return HudBar
