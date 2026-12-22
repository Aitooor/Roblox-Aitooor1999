--!strict
local theme = require(script.Parent.UiTheme)
local value = ""

return function(widget: ((Frame) -> GuiObject) -> (), remotes: any, t: any, card: any)
    local function redeem()
        if #value > 0 and #value <= 32 then
            remotes.RedeemCode:FireServer(value)
            value = ""
        end
    end
    widget(function(parent: Frame): GuiObject
        local box = Instance.new("TextBox")
        box.Name, box.Text, box.PlaceholderText = "EventCode", value, t("code")
        box.TextColor3, box.PlaceholderColor3 = Color3.new(1, 1, 1), Color3.fromRGB(205, 195, 248)
        box.Font, box.TextSize, box.BackgroundColor3 = Enum.Font.GothamBold, 18, theme.BG_DARK
        box.ClearTextOnFocus, box.Parent = false, parent
        theme.corner(box, 12)
        box:GetPropertyChangedSignal("Text"):Connect(function()
            value = box.Text
        end)
        box.FocusLost:Connect(function(enter)
            if enter then
                redeem()
            end
        end)
        return box
    end)
    card(t("redeem"), theme.GREEN, redeem)
end
