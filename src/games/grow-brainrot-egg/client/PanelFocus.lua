--!strict
local gui = game:GetService("GuiService")
local inputs = game:GetService("UserInputService")
local Focus = {}

function Focus.before(grid: ScrollingFrame): number?
    local selected = gui.SelectedObject
    if selected and selected:IsDescendantOf(grid) then
        local order = selected.LayoutOrder
        gui.SelectedObject = nil
        return order
    end
    if not selected and inputs.PreferredInput == Enum.PreferredInput.Gamepad then
        return 1
    end
    return nil
end

function Focus.restore(grid: ScrollingFrame, order: number?)
    local screen = grid:FindFirstAncestorOfClass("ScreenGui")
    if not order or (screen and screen:FindFirstChild("ActionShield")) then
        return
    end
    local closest: GuiObject? = nil
    local distance = math.huge
    for _, child in grid:GetChildren() do
        if child:IsA("GuiObject") and child.Selectable and child.Visible then
            local delta = math.abs(child.LayoutOrder - order)
            if delta < distance then
                closest, distance = child, delta
            end
        end
    end
    local shell = grid.Parent
    if not closest and shell then
        closest = shell:FindFirstChildWhichIsA("TextButton")
    end
    if closest and grid:IsDescendantOf(game) then
        gui.SelectedObject = closest
    end
end
return Focus
