--!strict
-- Compact bottom-center oscillating timing bar with a green sweet-spot zone and one reel button.

local RunService = game:GetService("RunService")

local TimingBar = {}

function TimingBar.new(parent: Instance, zoneWidth: number, onReel: (number) -> ())
    local gui = Instance.new("Frame")
    gui.Name = "FishingBar"
    gui.AnchorPoint = Vector2.new(0.5, 1)
    gui.Position = UDim2.new(0.5, 0, 1, -24)
    gui.Size = UDim2.fromOffset(280, 56)
    gui.BackgroundColor3 = Color3.fromRGB(25, 35, 55)
    gui.Visible = false
    gui.Parent = parent

    local zone = Instance.new("Frame")
    zone.AnchorPoint = Vector2.new(0.5, 0)
    zone.Position = UDim2.fromScale(0.5, 0)
    zone.Size = UDim2.fromScale(zoneWidth, 0.5)
    zone.BackgroundColor3 = Color3.fromRGB(80, 220, 110)
    zone.Parent = gui

    local cursor = Instance.new("Frame")
    cursor.AnchorPoint = Vector2.new(0.5, 0)
    cursor.Size = UDim2.new(0, 4, 0.5, 0)
    cursor.BackgroundColor3 = Color3.new(1, 1, 1)
    cursor.Parent = gui

    local button = Instance.new("TextButton")
    button.Position = UDim2.fromScale(0, 0.5)
    button.Size = UDim2.fromScale(1, 0.5)
    button.Text = "REEL"
    button.Parent = gui

    local position, direction, connection = 0, 1, nil :: RBXScriptConnection?
    local api = {}

    function api.start()
        position, direction = 0, 1
        gui.Visible = true
        if connection then
            connection:Disconnect()
        end
        connection = RunService.RenderStepped:Connect(function(dt: number)
            position += direction * dt * 1.2
            if position >= 1 or position <= 0 then
                position = math.clamp(position, 0, 1)
                direction = -direction
            end
            cursor.Position = UDim2.fromScale(position, 0)
        end)
    end

    function api.stop()
        gui.Visible = false
        if connection then
            connection:Disconnect()
            connection = nil
        end
    end

    button.Activated:Connect(function()
        local at = position
        api.stop()
        onReel(at)
    end)

    function api.destroy()
        api.stop()
        gui:Destroy()
    end

    return api
end

return TimingBar
