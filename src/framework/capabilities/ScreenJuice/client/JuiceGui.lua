--!strict
-- Builds the ScreenJuice ScreenGui overlay (flash frame + border vignette stroke).

local Players = game:GetService("Players")

local JuiceGui = {}

export type GuiHandles = {
    gui: ScreenGui,
    flashFrame: Frame,
    vignetteStroke: UIStroke,
}

function JuiceGui.toColor3(raw: any): Color3
    if type(raw) == "table" and #raw == 3 then
        local r = math.clamp(tonumber(raw[1]) or 255, 0, 255)
        local g = math.clamp(tonumber(raw[2]) or 255, 0, 255)
        local b = math.clamp(tonumber(raw[3]) or 255, 0, 255)
        return Color3.fromRGB(r, g, b)
    end
    return Color3.fromRGB(255, 255, 255)
end

function JuiceGui.create(): GuiHandles
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    local gui = Instance.new("ScreenGui")
    gui.Name = "ScreenJuiceGui"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 900
    gui.Parent = playerGui

    local flashFrame = Instance.new("Frame")
    flashFrame.Name = "Flash"
    flashFrame.Size = UDim2.fromScale(1, 1)
    flashFrame.BorderSizePixel = 0
    flashFrame.BackgroundTransparency = 1
    flashFrame.ZIndex = 1
    flashFrame.Parent = gui

    local vignetteFrame = Instance.new("Frame")
    vignetteFrame.Name = "Vignette"
    vignetteFrame.Size = UDim2.fromScale(1, 1)
    vignetteFrame.BorderSizePixel = 0
    vignetteFrame.BackgroundTransparency = 1
    vignetteFrame.ZIndex = 2
    vignetteFrame.Parent = gui

    local vignetteStroke = Instance.new("UIStroke")
    vignetteStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    vignetteStroke.Thickness = 56
    vignetteStroke.Transparency = 1
    vignetteStroke.Parent = vignetteFrame

    return {
        gui = gui,
        flashFrame = flashFrame,
        vignetteStroke = vignetteStroke,
    }
end

return JuiceGui
