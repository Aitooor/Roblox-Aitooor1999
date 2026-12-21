--!strict
local gold = Color3.fromRGB(255, 202, 63)
return function(player: Player, profile: any, character: Model?)
    local vip = profile.ownedPasses.vip == true
    local day = math.floor(os.time() / 86400)
    if vip and day > profile.vipDay then
        profile.vipDay = day
        profile.freeSpins += 1
    end
    player:SetAttribute("EggVIP", vip)
    if not character then
        return
    end
    local hum = character:FindFirstChildOfClass("Humanoid")
    if hum and profile.ownedPasses.super_speed then
        hum.WalkSpeed = 26
    end
    local head = character:FindFirstChild("Head")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not head or not root then
        return
    end
    for _, part in { head, root } do
        local previous = part:FindFirstChild("EggVIP")
        if previous then
            previous:Destroy()
        end
    end
    if not vip then
        return
    end
    local badge = Instance.new("BillboardGui")
    badge.Name = "EggVIP"
    badge.Size = UDim2.fromOffset(168, 26)
    badge.StudsOffset = Vector3.new(0, 2, 0)
    badge.MaxDistance = 70
    badge.Parent = head
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.Text = "★ VIP  " .. player.DisplayName
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextColor3 = gold
    label.TextStrokeTransparency = 0.1
    label.TextScaled = true
    label.Parent = badge
    local stars = Instance.new("ParticleEmitter")
    stars.Name = "EggVIP"
    stars.Color = ColorSequence.new(gold)
    stars.LightEmission = 1
    stars.Rate = 6
    stars.Lifetime = NumberRange.new(1, 1.5)
    stars.SpreadAngle = Vector2.new(45, 45)
    stars.Speed = NumberRange.new(2, 3)
    stars.Size = NumberSequence.new(0.25, 0)
    stars.Parent = root
end
