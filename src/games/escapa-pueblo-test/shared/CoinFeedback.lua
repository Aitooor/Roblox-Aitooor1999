--!strict
-- The server increments this only for awards. Spending or loading a profile cannot trigger it.
return function(player: Player, floating: any)
    local last = player:GetAttribute("RoundRewards") or 0
    local side = 1
    player:GetAttributeChangedSignal("RoundRewards"):Connect(function()
        local total = player:GetAttribute("RoundRewards") or 0
        local delta = total - last
        last = total
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local camera = workspace.CurrentCamera
        if delta > 0 and root and root:IsA("BasePart") and camera then
            local pos = root.Position + camera.CFrame.RightVector * (side * 2.2) + Vector3.yAxis * 1.5
            floating.show(pos, "coin", delta)
            side = -side
        end
    end)
end
