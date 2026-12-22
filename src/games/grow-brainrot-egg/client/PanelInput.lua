--!strict
local gui = game:GetService("GuiService")
local inputs = game:GetService("UserInputService")
local keys = Enum.KeyCode
local tabs = require(script.Parent.ModalTabs).ids
local parentOf = require(script.Parent.MenuParent)
local Actions = require(script.Parent.PanelActions)
local PanelInput = {}

function PanelInput.handle(key: Enum.KeyCode, _shell: Frame, current: string?, open: (string) -> (), close: () -> ())
    if key == keys.ButtonB or key == keys.Escape then
        if current then
            local parent = parentOf(current)
            if parent then
                open(parent)
            else
                close()
            end
        end
        return
    end
    if key == keys.ButtonY then
        if current then
            close()
        else
            open("pets")
        end
        return
    end
    if not current or (key ~= keys.ButtonL1 and key ~= keys.ButtonR1) then
        return
    end
    local index = table.find(tabs, current)
    if not index and #tabs > 0 then
        open(tabs[1])
        return
    end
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
    local unbind = Actions.bind(shell, close, function()
        PanelInput.handle(keys.ButtonB, shell, current(), open, close)
    end)
    local connection = inputs.InputBegan:Connect(function(input, processed)
        if
            (
                shell.Parent
                and (
                    shell.Parent:FindFirstChild("ActionShield")
                    or shell.Parent:FindFirstChild("HatchCinematicOverlay")
                    or (shell.Parent:GetAttribute("TriplePrompt") and input.KeyCode == keys.ButtonY)
                )
            )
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
        unbind()
    end)
end
return PanelInput
