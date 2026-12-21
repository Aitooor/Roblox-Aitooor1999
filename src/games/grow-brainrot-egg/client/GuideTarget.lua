--!strict
local player = game.Players.LocalPlayer
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local Journey = require(shared.Journey)
local text = require(script.Parent.JourneyText)

local function nearest(pos: Vector3, crystal: boolean): Vector3?
    local world = workspace:FindFirstChild("BrainrotWorld")
    local folder = world and world:FindFirstChild("MeadowMeteors")
    local best, distance = nil, math.huge
    if folder then
        for _, part in folder:GetChildren() do
            if part:IsA("BasePart") and (part:GetAttribute("ZoneMult") == 3) == crystal then
                local d = (part.Position - pos).Magnitude
                if d < distance then
                    best, distance = part.Position, d
                end
            end
        end
    end
    return best
end

return function(s: any): Vector3?
    local root = player.Character and player.Character.PrimaryPart
    if not root then
        return nil
    end
    local pos = root.Position
    local goal = Journey.target(s.rebirths)
    local world = workspace:FindFirstChild("BrainrotWorld")
    local pads = world and world:FindFirstChild("FloorPads")
    local egg = pads and pads:FindFirstChild("Pad_Egg_meteor_egg")
    if egg and egg:IsA("BasePart") then
        local prompt = egg:FindFirstChild("PromptX1")
        if prompt and prompt:IsA("ProximityPrompt") then
            prompt.ActionText = if s.starterEgg
                then "🎁 " .. text("gift")
                else "×1 • " .. require(shared.Eggs).quote(
                    require(shared.Eggs).byId("meteor_egg"),
                    workspace:GetServerTimeNow()
                )
        end
    end
    local function pad(name: string): Vector3?
        local part = pads and pads:FindFirstChild("Pad_" .. name)
        return if part and part:IsA("BasePart") then part.Position else nil
    end
    local target: Vector3? = nil
    local detail = ""
    if s.starterEgg then
        goal, target = "gift", pad("Egg_meteor_egg")
    elseif s.challengeDone then
        if s.coins >= s.rebirthCost then
            goal, target = "rebirth", pad("Rebirth")
        elseif s.equippedTool == "wooden_bat" and s.coins >= 100 then
            goal, target = "upgrade", pad("UpgradeTool")
        else
            goal, target = "mine", nearest(pos, pos.Z < -171)
        end
        detail = "  •  "
            .. require(script.Parent.NumberFormat).compact(s.coins)
            .. " / "
            .. require(script.Parent.NumberFormat).compact(s.rebirthCost)
    elseif goal == "nest" then
        local total = 0
        for _, n in s.essences do
            total += n
        end
        if total > 0 then
            target = player:GetAttribute("NestPosition")
        else
            goal, target = "mine", nearest(pos, false)
        end
        detail = "  •  " .. s.giantEgg.energy .. "/" .. s.giantEgg.goal
    else
        local gate = if pos.Z > -171 then 2 elseif goal == "boss" and pos.Z > -269 then 3 else nil
        local map = workspace:FindFirstChild("PhysicalMap")
        local door = gate and map and map:FindFirstChild("ZoneGateBarrier_" .. gate)
        if door and door:IsA("BasePart") then
            target = door.Position
        elseif goal == "crystal" then
            target = nearest(pos, true)
        else
            target = Vector3.new(0, 5, -320)
        end
    end
    player:SetAttribute("JourneyHint", text(goal) .. detail)
    return target
end
