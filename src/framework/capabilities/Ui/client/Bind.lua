--!strict
-- Bind: wires the screen's controls (resize, toggle, close, backdrop, M hotkey) to open and close.

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Look = require(script.Parent.Look)
local Types = require(script.Parent.Types)
local setOpen = require(script.Parent.Visibility)

local function bind(current: Types.State)
    current.scale.Scale = Look.scaleFor(current.gui.AbsoluteSize)
    current.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        current.scale.Scale = Look.scaleFor(current.gui.AbsoluteSize)
    end)
    current.toggle.Activated:Connect(function()
        setOpen(current, not current.open)
    end)
    current.closeBtn.Activated:Connect(function()
        setOpen(current, false)
    end)
    current.backdrop.Activated:Connect(function()
        if current.open then
            setOpen(current, false)
        end
    end)
    current.inputConn = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
        if gameProcessed then
            return
        end
        if input.KeyCode == Enum.KeyCode.M then
            setOpen(current, not current.open)
        end
    end)
    GuiService.SelectedObject = current.toggle
end

return bind
