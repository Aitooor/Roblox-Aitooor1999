--!strict
-- Keeps the HP bar in step with the local character's Humanoid.

local TweenService = game:GetService("TweenService")

local Store = require(script.Parent.Store)
local Types = require(script.Parent.Types)

local Health = {}

local function healthColor(ratio: number): Color3
    if ratio > 0.5 then
        return Color3.fromRGB(72, 208, 128)
    elseif ratio > 0.25 then
        return Color3.fromRGB(240, 184, 64)
    end
    return Color3.fromRGB(235, 78, 78)
end

local function updateHealth(current: Types.State, health: number, maxHealth: number)
    local safeMax = math.max(1, maxHealth)
    local ratio = math.clamp(health / safeMax, 0, 1)
    current.hpText.Text = `{math.ceil(math.max(0, health))} / {math.ceil(safeMax)}`

    if current.hpTween then
        current.hpTween:Cancel()
    end
    local tween = TweenService:Create(
        current.hpFill,
        TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = UDim2.fromScale(ratio, 1), BackgroundColor3 = healthColor(ratio) }
    )
    current.hpTween = tween
    tween:Play()
end

function Health.bindCharacter(current: Types.State, character: Model)
    for _, conn in ipairs(current.charConnections) do
        conn:Disconnect()
    end
    current.charConnections = {}

    task.spawn(function()
        local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
        if not humanoid or not humanoid:IsA("Humanoid") or Store.get() ~= current or not current.running then
            return
        end
        updateHealth(current, humanoid.Health, humanoid.MaxHealth)

        table.insert(
            current.charConnections,
            humanoid.HealthChanged:Connect(function(newHealth: number)
                updateHealth(current, newHealth, humanoid.MaxHealth)
            end)
        )
        table.insert(
            current.charConnections,
            humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(function()
                updateHealth(current, humanoid.Health, humanoid.MaxHealth)
            end)
        )
    end)
end

return Health
