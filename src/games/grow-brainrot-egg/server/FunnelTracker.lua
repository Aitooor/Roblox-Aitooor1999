--!strict
-- Deduplicated onboarding analytics funnel tracker backed by AnalyticsService.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")

local FunnelTracker = {}

local loggedSteps: { [Player]: { [number]: boolean } } = {}
local started = false

local function logStep(player: Player, stepNum: number, name: string)
    pcall(function()
        AnalyticsService:LogOnboardingFunnelStepEvent(player, stepNum, name)
    end)
end

function FunnelTracker.step(player: Player, stepNum: number, name: string)
    local steps = loggedSteps[player]
    if not steps then
        steps = {}
        loggedSteps[player] = steps
    end
    if steps[stepNum] then
        return
    end
    steps[stepNum] = true
    logStep(player, stepNum, name)
end

local function onPlayerAdded(player: Player)
    FunnelTracker.step(player, 1, "Joined")
end

local function onPlayerRemoving(player: Player)
    loggedSteps[player] = nil
end

function FunnelTracker.start()
    if started then
        return
    end
    started = true
    Players.PlayerAdded:Connect(onPlayerAdded)
    Players.PlayerRemoving:Connect(onPlayerRemoving)
    for _, player in ipairs(Players:GetPlayers()) do
        onPlayerAdded(player)
    end
end

return FunnelTracker
