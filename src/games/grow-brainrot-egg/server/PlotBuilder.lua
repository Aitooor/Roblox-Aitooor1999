--!strict
-- Preserves physical Studio map when Workspace.PhysicalMap exists; otherwise builds Cosmic Plaza.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local PlazaProps = require(script.Parent.PlazaProps)
local PlotDecor = require(script.Parent.PlotDecor)
local WP = require(script.Parent.WorldPrimitives)

export type Plot = {
    index: number,
    origin: Vector3,
    meteorZone: Vector3,
    laneStart: Vector3,
    folder: Folder,
    owner: Player?,
}

local PlotBuilder = {}
local plots: { Plot } = {}
local playerPlot: { [Player]: Plot } = {}

function PlotBuilder.build(): (Vector3, { Plot })
    local existing = Workspace:FindFirstChild("BrainrotWorld")
    if existing then
        existing:Destroy()
    end
    local root = Instance.new("Folder")
    root.Name = "BrainrotWorld"
    root.Parent = Workspace

    local hasPhysical = Workspace:FindFirstChild("PhysicalMap") ~= nil
    local anchors = Workspace:FindFirstChild("MapAnchors")
    local bossMarker = if anchors then anchors:FindFirstChild("BossCenter") else nil
    local bossCenter = if bossMarker and bossMarker:IsA("BasePart")
        then bossMarker.Position
        else Vector3.new(0, 6.2, -148)

    if not hasPhysical then
        require(script.Parent.CosmicLighting)()
        WP.buildPlaza(root)
    end
    task.spawn(require(script.Parent.PlazaBoards), root)

    table.clear(plots)
    for i = 1, 6 do
        local ang = ((i - 1) / 6) * math.pi * 2
        local origin = Vector3.new(math.cos(ang) * 76, 0.8, math.sin(ang) * 76)
        local folder = Instance.new("Folder")
        folder.Name = "Plot" .. tostring(i)
        folder.Parent = root
        if not hasPhysical then
            require(script.Parent.PlotIsland)(folder, origin)
            PlotDecor.decorate(folder, i, origin, ang)
            PlazaProps.buildIncubator(folder, origin + Vector3.new(-9, 1, -8))
        end
        table.insert(plots, {
            index = i,
            origin = origin,
            meteorZone = origin + Vector3.new(6, 3.2, 0),
            laneStart = origin + Vector3.new(-10, 2.2, 6),
            folder = folder,
            owner = nil,
        })
    end

    Players.PlayerRemoving:Connect(function(plr: Player)
        if playerPlot[plr] then
            local pets = playerPlot[plr].folder:FindFirstChild("Pets")
            if pets then
                pets:Destroy()
            end
            playerPlot[plr].owner = nil
            playerPlot[plr] = nil
        end
    end)
    return bossCenter, plots
end

function PlotBuilder.assign(player: Player): Plot?
    if playerPlot[player] then
        return playerPlot[player]
    end
    for _, p in ipairs(plots) do
        if not p.owner then
            p.owner = player
            playerPlot[player] = p
            return p
        end
    end
    return nil
end

return PlotBuilder
