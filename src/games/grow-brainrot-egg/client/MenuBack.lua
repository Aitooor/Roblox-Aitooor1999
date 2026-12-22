--!strict
local Theme = require(script.Parent.UiTheme)
local parentOf = require(script.Parent.MenuParent)

return function(shell: Frame, open: (string) -> ())
    local target: string? = nil
    local button = Theme.pillButton(
        shell,
        "‹",
        Color3.fromRGB(94, 75, 181),
        UDim2.fromOffset(10, 6),
        UDim2.fromOffset(38, 34),
        function()
            if target then
                open(target)
            end
        end
    )
    button.Name, button.ZIndex, button.Visible = "MenuBack", 5, false
    return function(tab: string?): boolean
        target = parentOf(tab)
        button.Visible = target ~= nil
        return button.Visible
    end
end
