--!strict
local gui = game:GetService("GuiService")
local inputs = game:GetService("UserInputService")
local keys = Enum.KeyCode
local PanelInput = {}

function PanelInput.handle(key: Enum.KeyCode, shell: Frame, current: string?, open: (string) -> (), close: () -> ())
    if key == keys.ButtonB or key == keys.Escape then
        if current then
            close()
        end
        return
    end
    if key == keys.ButtonY then
        if current then
            close()
        else
            open("tools")
        end
        return
    end
    if not current or (key ~= keys.ButtonL1 and key ~= keys.ButtonR1) then
        return
    end
    local bar = shell.Parent and shell.Parent:FindFirstChild("EggTabs")
    if not bar then
        return
    end
    local tabs: { string } = {}
    for _, button in bar:GetChildren() do
        if button:IsA("GuiButton") then
            tabs[button.LayoutOrder] = button.Name
        end
    end
    local index = table.find(tabs, current)
    if index then
        local delta = if key == keys.ButtonR1 then 1 else -1
        open(tabs[(index - 1 + delta) % #tabs + 1])
    end
end

function PanelInput.bind(shell: Frame, current: () -> string?, open: (string) -> (), close: () -> ())
    shell.SelectionGroup = true
    shell.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
    shell.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
    shell.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
    shell.SelectionBehaviorRight = Enum.SelectionBehavior.Stop
    local connection = inputs.InputBegan:Connect(function(input, processed)
        if
            (shell.Parent and shell.Parent:FindFirstChild("ActionShield"))
            or processed
            or inputs:GetFocusedTextBox()
            or gui.MenuIsOpen
        then
            return
        end
        PanelInput.handle(input.KeyCode, shell, current(), open, close)
    end)
    shell.Destroying:Connect(function()
        connection:Disconnect()
    end)
end
return PanelInput
