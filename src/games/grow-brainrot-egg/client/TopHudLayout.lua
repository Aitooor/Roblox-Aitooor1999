--!strict
local GuiService = game:GetService("GuiService")

local Y = {
    CurrencyStrip = 10,
    MusicToggle = 9,
    LanguageToggle = 9,
    StatusBanner = 68,
    BossBar = 67,
    PlayerHealth = 108,
}

return function(gui: ScreenGui)
    local scale = gui:FindFirstChildWhichIsA("UIScale")
    if not scale then
        return
    end
    local function arrange()
        local topbar = GuiService.TopbarInset
        local topLeft = GuiService:GetGuiInset()
        local center = topLeft.X + gui.AbsoluteSize.X / 2
        local s = scale.Scale
        -- Move the centered strip into the rectangle Roblox leaves free of its own buttons.
        local canUseTopbar = topbar.Max.Y > topbar.Min.Y
            and center - 212 * s >= topbar.Min.X + 8
            and center + 324 * s <= topbar.Max.X - 8
        local offset = if canUseTopbar then (topbar.Min.Y - topLeft.Y) / s else 0
        for name, y in pairs(Y) do
            local node = gui:FindFirstChild(name)
            if node and node:IsA("GuiObject") then
                local pos = node.Position
                node.Position = UDim2.new(pos.X.Scale, pos.X.Offset, 0, y + offset)
            end
        end
    end
    local a = GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(arrange)
    local b = scale:GetPropertyChangedSignal("Scale"):Connect(arrange)
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
    gui.ChildAdded:Connect(arrange)
    gui.Destroying:Once(function()
        a:Disconnect()
        b:Disconnect()
    end)
    arrange()
end
