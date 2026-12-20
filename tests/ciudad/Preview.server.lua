local town = Instance.new("Folder", workspace)
town.Name = "Pueblo"
local houses = Instance.new("Folder", town)
houses.Name = "Casas"
local spawn = Instance.new("SpawnLocation")
spawn.Size = Vector3.new(38, 1, 29)
spawn.Position = Vector3.new(-5, -0.5, 30)
spawn.Color = Color3.fromHex("44506a")
spawn.Anchored = true
spawn.Duration = 0
spawn.Parent = town
require(script.Parent.Ciudad)(town, function()
    return {}
end, function(p)
    if p.Character then
        p.Character:PivotTo(CFrame.new(-5, 4, 30))
    end
end)
