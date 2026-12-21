--!strict
-- Server-side executor for reusable DevConsole commands.

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Commands = {}

export type Deps = {
    economy: any?,
    progress: any?,
    persistence: any?,
    onEvent: ((eventId: string, caller: Player) -> (boolean, string))?,
}

function Commands.execute(deps: Deps, caller: Player, cmdName: string, args: { any }): (boolean, string)
    if cmdName == "give-coins" then
        local amount = tonumber(args[1]) or 0
        local target = if typeof(args[2]) == "Instance" and args[2]:IsA("Player") then args[2] else caller
        if deps.economy and type(deps.economy.add) == "function" then
            deps.economy:add(target, math.floor(amount), "dev-console")
            return true, `Granted {math.floor(amount)} coins to {target.Name}`
        end
        return false, "Economy capability unavailable"
    end

    if cmdName == "set-stat" then
        local key = tostring(args[1] or "")
        local value = tonumber(args[2]) or 0
        if key ~= "" and deps.progress and type(deps.progress.set) == "function" then
            deps.progress:set(caller, key, value)
            return true, `Set {key} = {value}`
        end
        return false, "Progress capability unavailable or invalid key"
    end

    if cmdName == "teleport-pad" then
        local padName = tostring(args[1] or "")
        local target = if padName ~= "" then Workspace:FindFirstChild(padName, true) else nil
        local char = caller.Character
        local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
        if target and target:IsA("BasePart") and root and root:IsA("BasePart") then
            root.CFrame = target.CFrame + Vector3.new(0, 4, 0)
            return true, `Teleported to {padName}`
        end
        return false, `Pad not found: {padName}`
    end

    if cmdName == "trigger-event" then
        local eventId = tostring(args[1] or "")
        if deps.onEvent then
            return deps.onEvent(eventId, caller)
        end
        return false, `No event handler registered for {eventId}`
    end

    if cmdName == "reset-profile" then
        if not RunService:IsStudio() then
            return false, "reset-profile is restricted to Studio"
        end
        return true, "Profile reset requested in Studio"
    end

    return false, `Unknown command: {cmdName}`
end

return Commands
