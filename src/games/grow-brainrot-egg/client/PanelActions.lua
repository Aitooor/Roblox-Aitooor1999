--!strict
local context = game:GetService("ContextActionService")
local gui = game:GetService("GuiService")
local inputs = game:GetService("UserInputService")
local actionName = "BrainrotMenuConfirm"
local callbacks: { [GuiObject]: () -> () } = setmetatable({}, { __mode = "k" }) :: any
local Actions = {}

function Actions.register(button: GuiObject, action: () -> ())
    callbacks[button] = action
end

function Actions.bind(shell: Frame, close: () -> (), back: () -> ()): () -> ()
    context:BindActionAtPriority(actionName, function(_, state)
        local selected = gui.SelectedObject
        local screen = shell.Parent
        if
            not shell.Visible
            or not selected
            or not selected:IsDescendantOf(shell)
            or inputs:GetFocusedTextBox()
            or gui.MenuIsOpen
            or (screen and screen:FindFirstChild("ActionShield"))
        then
            return Enum.ContextActionResult.Pass
        end
        if state ~= Enum.UserInputState.Begin then
            return Enum.ContextActionResult.Sink
        end
        local callback = callbacks[selected]
        if selected:IsA("TextBox") then
            selected:CaptureFocus()
        elseif selected.Name == "CloseModal" then
            close()
        elseif selected.Name == "MenuBack" then
            back()
        elseif callback then
            callback()
        else
            return Enum.ContextActionResult.Pass
        end
        return Enum.ContextActionResult.Sink
    end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.ButtonA)
    return function()
        context:UnbindAction(actionName)
    end
end

return Actions
