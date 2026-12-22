--!strict
local Pages = require(game.ReplicatedStorage.Framework.Capability.Ui.PageModel)
local Visual = require(script.Parent.Visual)

return function(parent: Frame, onChange: (number) -> (), register: ((GuiObject, () -> ()) -> ())?)
    local bar = Instance.new("Frame")
    bar.Name = "PageControls"
    bar.Size, bar.Position = UDim2.new(1, -36, 0, 38), UDim2.new(0, 18, 1, -44)
    bar.BackgroundTransparency, bar.ZIndex, bar.Parent = 1, 8, parent
    local function button(text: string, x: number): TextButton
        local b = Instance.new("TextButton")
        b.Size, b.Position = UDim2.fromOffset(116, 36), UDim2.new(0.5, x, 0, 0)
        b.Text, b.Font, b.TextSize = text, Enum.Font.GothamBlack, 16
        b.BackgroundColor3, b.TextColor3 = Color3.fromRGB(71, 39, 120), Color3.new(1, 1, 1)
        b.ZIndex, b.Parent = 9, bar
        Visual.corner(b, 10)
        Visual.feedback(b)
        return b
    end
    local es = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"
    local prev = button(if es then "‹  ANTERIOR" else "‹  PREVIOUS", -180)
    local next = button(if es then "SIGUIENTE  ›" else "NEXT  ›", 64)
    local label = Instance.new("TextLabel")
    label.Size, label.Position = UDim2.fromOffset(112, 36), UDim2.new(0.5, -56, 0, 0)
    label.BackgroundTransparency, label.Font, label.TextSize = 1, Enum.Font.GothamBold, 18
    label.TextColor3, label.ZIndex, label.Parent = Color3.new(1, 1, 1), 9, bar
    local page, total = 1, 1
    local function previous()
        if page > 1 then
            onChange(page - 1)
        end
    end
    local function forward()
        if page < total then
            onChange(page + 1)
        end
    end
    prev.Activated:Connect(previous)
    next.Activated:Connect(forward)
    if register then
        register(prev, previous)
        register(next, forward)
    end
    return function(current: number, items: number, capacity: number): number
        total = Pages.count(items, capacity)
        page = Pages.clamp(current, items, capacity)
        label.Text = `{page} / {total}`
        prev.Visible, next.Visible = page > 1, page < total
        bar.Visible = total > 1
        return page
    end
end
