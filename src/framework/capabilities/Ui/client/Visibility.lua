--!strict
-- Visibility: opening and closing the panel, and where the gamepad starts.

local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Types = require(script.Parent.Types)

local OPEN_SECONDS = 0.18

-- A gamepad needs somewhere to start, and the place changes with the screen: the toggle while the
-- menu is shut, the selected tab while it is open.
local function focus(current: Types.State)
    local target = current.toggle
    if current.open then
        target = current.tabButtons[current.selected or ""] or select(2, next(current.tabButtons)) or current.toggle
    end
    GuiService.SelectedObject = target
end

local function setOpen(current: Types.State, open: boolean)
    current.open = open
    current.backdrop.Visible = open
    if open then
        current.panel.Visible = true
        current.panel.BackgroundTransparency = 1
    end

    local tween = TweenService:Create(
        current.panel,
        TweenInfo.new(OPEN_SECONDS, Enum.EasingStyle.Quad),
        { BackgroundTransparency = if open then 0 else 1 }
    )
    tween:Play()
    if not open then
        tween.Completed:Once(function()
            if not current.open then
                current.panel.Visible = false
            end
        end)
    end
    focus(current)
end

return setOpen
