--!strict
-- Top modal tab strip with luminous active underline, LB/RB hints, and click-outside backdrop.

local UiTheme = require(script.Parent.UiTheme)
local text = require(script.Parent.UiText)

local ModalTabs = {}

local TABS = {
    { id = "pets", label = "PETS" },
    { id = "book", key = "collection" },
    { id = "avatars", key = "avatars" },
    { id = "store", key = "store" },
    { id = "settings", label = "settings" },
}
ModalTabs.ids = { "pets", "book", "avatars", "store", "settings" }
local EXTRA_TITLES = {
    odds = true,
    pets = true,
    rewards = true,
    wheel = true,
    season = true,
    tools = true,
    eggs = true,
    fuse = true,
    rebirth = true,
    trade = true,
    settings = true,
}

local function makeHint(parent: Instance, hint: string, order: number)
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.LayoutOrder, lbl.BackgroundTransparency = UDim2.fromOffset(26, 24), order, 1
    lbl.Font, lbl.TextSize, lbl.TextColor3 = Enum.Font.GothamBlack, 10, UiTheme.BORDER
    lbl.ZIndex = 5
    lbl.Text, lbl.Parent = hint, parent
end

function ModalTabs.build(gui: ScreenGui, shell: Frame, t: (string) -> string, onOpen: (string) -> (), onClose: () -> ())
    local backdrop = Instance.new("TextButton")
    backdrop.Name, backdrop.Size, backdrop.ZIndex = "ModalBackdrop", UDim2.fromScale(1, 1), 1
    backdrop.BackgroundColor3, backdrop.BackgroundTransparency = Color3.fromRGB(8, 8, 22), 0.45
    backdrop.Text, backdrop.AutoButtonColor, backdrop.Visible, backdrop.Parent = "", false, false, gui
    backdrop.Activated:Connect(onClose)
    shell.ZIndex = 2

    local strip = Instance.new("Frame")
    strip.Name, strip.Position, strip.Size = "ModalTabStrip", UDim2.fromOffset(18, 50), UDim2.new(1, -36, 0, 28)
    strip.BackgroundTransparency, strip.ZIndex, strip.Parent = 1, 4, shell
    local layout = Instance.new("UIListLayout")
    layout.FillDirection, layout.Padding = Enum.FillDirection.Horizontal, UDim.new(0, 4)
    layout.HorizontalAlignment, layout.VerticalAlignment =
        Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
    layout.SortOrder, layout.Parent = Enum.SortOrder.LayoutOrder, strip

    local header = shell:FindFirstChildWhichIsA("TextLabel")
    local buttons: { [string]: TextButton } = {}
    local bars: { [string]: Frame } = {}

    makeHint(strip, "[LB]", 0)
    for i, entry in ipairs(TABS) do
        local btn = Instance.new("TextButton")
        btn.ZIndex = 5
        btn.Name, btn.LayoutOrder, btn.Size = "Tab_" .. entry.id, i, UDim2.fromOffset(92, 28)
        btn.BackgroundColor3, btn.TextColor3 = UiTheme.BG_DARK, UiTheme.TEXT
        btn.Font, btn.TextSize, btn.TextTruncate = Enum.Font.GothamBlack, 12, Enum.TextTruncate.AtEnd
        btn.Text, btn.Parent = if entry.label then text(entry.label) else t(entry.key or ""), strip
        UiTheme.corner(btn, 8)
        UiTheme.stroke(btn, UiTheme.BORDER, 1)
        UiTheme.feedback(btn)
        local bar = Instance.new("Frame")
        bar.Size, bar.AnchorPoint = UDim2.new(1, -8, 0, 3), Vector2.new(0.5, 1)
        bar.Position, bar.BackgroundColor3 = UDim2.new(0.5, 0, 1, -1), UiTheme.GOLD
        bar.ZIndex = 6
        bar.BorderSizePixel, bar.Visible, bar.Parent = 0, false, btn
        btn.Activated:Connect(function()
            onOpen(entry.id)
        end)
        buttons[entry.id], bars[entry.id] = btn, bar
    end
    makeHint(strip, "[RB]", #TABS + 1)

    return {
        setActive = function(tab: string?)
            gui:SetAttribute("PanelOpen", tab ~= nil)
            backdrop.Visible = tab ~= nil
            if header then
                local custom = if tab then EXTRA_TITLES[tab] else nil
                header.Text = if custom and tab then text(tab) elseif tab then string.upper(t(tab)) else t("title")
            end
            for id, btn in pairs(buttons) do
                local active = id == tab
                btn.BackgroundColor3 = if active then UiTheme.BG_TOP else UiTheme.BG_DARK
                bars[id].Visible = active
            end
        end,
    }
end

return ModalTabs
