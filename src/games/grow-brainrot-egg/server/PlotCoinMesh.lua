--!strict
local ServerStorage = game:GetService("ServerStorage")

return function(parent: BasePart)
    local palette = ServerStorage:FindFirstChild("MapPalette")
    local tpl = if palette then palette:FindFirstChild("HeroCoinStack") else nil
    if tpl and tpl:IsA("Model") then
        local m = tpl:Clone()
        m.Name = "CoinStack3D"
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
            end
        end
        m:PivotTo(parent.CFrame)
        m.Parent = parent
        parent.Transparency = 1
    end
    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range, light.Parent = Color3.fromRGB(255, 214, 62), 1.6, 10, parent
end
