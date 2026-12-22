--!strict
local Theme = require(script.Parent.UiTheme)
local text = require(script.Parent.UiText)
local NumberFormat = require(script.Parent.NumberFormat)
local tabTile = require(script.Parent.MenuTabTile)
local menuBack = require(script.Parent.MenuBack)
local parentOf = require(script.Parent.MenuParent)
local ModalTabs = {}
local es = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"
local rgb = Color3.fromRGB
local TABS = {
    { id = "pets", es = "PETS", en = "PETS", color = rgb(39, 133, 238) },
    { id = "eggs", es = "HUEVOS", en = "EGGS", color = rgb(166, 74, 238) },
    { id = "tools", es = "PICOS", en = "TOOLS", color = rgb(30, 172, 190) },
    { id = "book", es = "LIBRO", en = "BOOK", color = rgb(131, 84, 235) },
    { id = "fuse", es = "FUSIÓN", en = "FUSION", color = rgb(219, 64, 194) },
    { id = "avatars", es = "AVATARES", en = "AVATARS", color = rgb(230, 68, 143) },
    { id = "rewards", es = "PREMIOS", en = "REWARDS", color = rgb(228, 149, 24) },
    { id = "rebirth", es = "RENACER", en = "REBIRTH", color = rgb(220, 99, 35) },
    { id = "trade", es = "CAMBIOS", en = "TRADE", color = rgb(27, 163, 133) },
    { id = "store", es = "TIENDA", en = "SHOP", color = rgb(218, 147, 30) },
    { id = "settings", es = "AJUSTES", en = "SETTINGS", color = rgb(97, 108, 158) },
}
ModalTabs.ids = {}
for _, tab in TABS do
    table.insert(ModalTabs.ids, tab.id)
end

function ModalTabs.build(gui: ScreenGui, shell: Frame, t: (string) -> string, onOpen: (string) -> (), onClose: () -> ())
    local backdrop = Instance.new("TextButton")
    backdrop.Name, backdrop.Size, backdrop.ZIndex = "ModalBackdrop", UDim2.fromScale(1, 1), 1
    backdrop.BackgroundColor3, backdrop.BackgroundTransparency = rgb(8, 8, 22), 0.3
    backdrop.Text, backdrop.AutoButtonColor, backdrop.Visible, backdrop.Parent = "", false, false, gui
    backdrop.Activated:Connect(onClose)
    shell.Active, shell.ZIndex = true, 2
    local strip = Instance.new("Frame")
    strip.Name, strip.Position, strip.Size = "ModalTabStrip", UDim2.fromOffset(18, 50), UDim2.new(1, -36, 0, 68)
    strip.BackgroundTransparency, strip.ZIndex, strip.Parent = 1, 4, shell
    local grid = Instance.new("UIGridLayout")
    grid.CellSize, grid.CellPadding = UDim2.fromOffset(105, 36), UDim2.fromOffset(5, 4)
    grid.FillDirectionMaxCells, grid.SortOrder, grid.Parent = 6, Enum.SortOrder.LayoutOrder, strip

    local header = shell:FindFirstChildWhichIsA("TextLabel")
    if header then
        header.Size = UDim2.new(1, -238, 0, 44)
    end
    local wallet = Instance.new("TextLabel")
    wallet.Name, wallet.Size, wallet.Position = "MenuWallet", UDim2.fromOffset(148, 32), UDim2.new(1, -210, 0, 7)
    wallet.BackgroundColor3, wallet.TextColor3 = rgb(102, 62, 16), Theme.GOLD
    wallet.Font, wallet.TextSize, wallet.ZIndex = Enum.Font.GothamBlack, 17, 5
    wallet.Text, wallet.Parent = "$ 0", shell
    Theme.corner(wallet, 10)
    Theme.stroke(wallet, Theme.GOLD, 2)
    local showBack = menuBack(shell, onOpen)

    local buttons: { [string]: TextButton } = {}
    for i, entry in TABS do
        local btn = Instance.new("TextButton")
        btn.Name, btn.LayoutOrder, btn.ZIndex = "Tab_" .. entry.id, i, 5
        btn.BackgroundColor3, btn.TextColor3 = entry.color:Lerp(Theme.BG_DARK, 0.62), Theme.TEXT
        tabTile(btn, if entry.id == "settings" then "auto" else entry.id, if es then entry.es else entry.en, function()
            onOpen(entry.id)
        end)
        btn.Parent = strip
        Theme.corner(btn, 9)
        Theme.stroke(btn, entry.color, 1.5)
        Theme.feedback(btn)
        buttons[entry.id] = btn
    end
    return {
        setBalance = function(coins: number)
            wallet.Text = "$ " .. NumberFormat.compact(coins)
        end,
        setActive = function(tab: string?)
            gui:SetAttribute("PanelOpen", tab ~= nil)
            backdrop.Visible = tab ~= nil
            local canGoBack = showBack(tab)
            if header then
                local entry = tab and table.find(ModalTabs.ids, tab)
                header.Position = UDim2.fromOffset(if canGoBack then 58 else 20, 2)
                header.Text = if entry
                    then string.upper(if es then TABS[entry].es else TABS[entry].en)
                    elseif tab then string.upper(text(tab:match("^(%a+):") or tab))
                    else t("title")
            end
            local section = tab
            while parentOf(section) do
                section = parentOf(section)
            end
            for _, entry in TABS do
                local btn = buttons[entry.id]
                local active = entry.id == section
                btn.BackgroundColor3 = if active then entry.color else entry.color:Lerp(Theme.BG_DARK, 0.62)
            end
        end,
    }
end
return ModalTabs
