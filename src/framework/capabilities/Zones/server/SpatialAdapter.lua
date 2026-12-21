--!strict
-- SpatialAdapter: wraps Wally ZonePlus when present, with a throttled overlap fallback.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SpatialAdapter = {}

local function tryLoadZonePlus(): any?
    local ok, mod = pcall(function()
        local pkgs = ReplicatedStorage:FindFirstChild("Packages")
        local pkg = if pkgs then pkgs:FindFirstChild("ZonePlus") else nil
        if pkg and pkg:IsA("ModuleScript") then
            return require(pkg)
        end
        return nil
    end)
    return if ok then mod else nil
end

function SpatialAdapter.watchPart(
    part: BasePart,
    onEnter: (player: Player) -> (),
    onExit: ((player: Player) -> ())?
): () -> ()
    local zoneLib = tryLoadZonePlus()
    if zoneLib and type(zoneLib.new) == "function" then
        local ok, zone = pcall(function()
            return zoneLib.new(part)
        end)
        if ok and zone then
            zone.playerEntered:Connect(onEnter)
            if onExit then
                zone.playerExited:Connect(onExit)
            end
            return function()
                pcall(function()
                    zone:destroy()
                end)
            end
        end
    end

    local inside: { [Player]: boolean } = {}
    local elapsed = 0
    local conn = RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.2 then
            return
        end
        elapsed = 0
        local seen: { [Player]: boolean } = {}
        local hits = Workspace:GetPartsInPart(part)
        for _, hit in hits do
            local model = hit:FindFirstAncestorOfClass("Model")
            local plr = if model then Players:GetPlayerFromCharacter(model) else nil
            if plr and not seen[plr] then
                seen[plr] = true
                if not inside[plr] then
                    inside[plr] = true
                    onEnter(plr)
                end
            end
        end
        for plr in pairs(inside) do
            if not seen[plr] then
                inside[plr] = nil
                if onExit then
                    onExit(plr)
                end
            end
        end
    end)

    return function()
        conn:Disconnect()
        table.clear(inside)
    end
end

return SpatialAdapter
