--!strict
-- ModalTabs: helper for horizontal tab buttons + LB/RB cycling inside ModalKit.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KitTheme = require(ReplicatedStorage.Framework.Capability.Ui.KitTheme)

local ModalTabs = {}

export type TabDef = { id: string, label: string }

function ModalTabs.build(panel: Frame, tabs: { TabDef }, onTab: (id: string) -> ())
    local tabBar = Instance.new("Frame")
    tabBar.Name = "TabBar"
    tabBar.Position = UDim2.fromOffset(22, 60)
    tabBar.Size = UDim2.new(1, -44, 0, 40)
    tabBar.BackgroundTransparency = 1
    tabBar.ZIndex = 42
    tabBar.Parent = panel

    local tl = Instance.new("UIListLayout")
    tl.FillDirection = Enum.FillDirection.Horizontal
    tl.Padding = UDim.new(0, 10)
    tl.Parent = tabBar

    local activeIdx = 1
    local buttons: { TextButton } = {}

    local function setActive(idx: number)
        if #tabs == 0 then
            return
        end
        activeIdx = ((idx - 1) % #tabs) + 1
        for i, b in buttons do
            local isSel = i == activeIdx
            b.BackgroundColor3 = if isSel then KitTheme.Colors.TabActive else KitTheme.Colors.TabInactive
            b.TextColor3 = if isSel then Color3.fromRGB(24, 18, 48) else KitTheme.Colors.TextPrimary
        end
        onTab(tabs[activeIdx].id)
    end

    for i, def in tabs do
        local b = Instance.new("TextButton")
        b.Name = `Tab_{def.id}`
        b.Size = UDim2.fromOffset(148, 38)
        b.Font = Enum.Font.GothamBlack
        b.TextSize = 15
        b.Text = def.label
        b.ZIndex = 43
        b.Parent = tabBar
        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 12)
        bc.Parent = b
        b.Activated:Connect(function()
            setActive(i)
        end)
        table.insert(buttons, b)
    end

    return {
        setActive = setActive,
        step = function(delta: number)
            setActive(activeIdx + delta)
        end,
        selectId = function(tabId: string?)
            if tabId then
                for i, def in tabs do
                    if def.id == tabId then
                        setActive(i)
                        return
                    end
                end
            end
            setActive(activeIdx)
        end,
    }
end

return ModalTabs
