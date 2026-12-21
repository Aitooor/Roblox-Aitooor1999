--!strict
-- Anchors the 6 personal plots to MapAnchors.PlotAnchor_1..6 and updates OwnerBoard signs.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local AnchorUtil = require(script.Parent.AnchorUtil)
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
local plots, playerPlot = {} :: { Plot }, {} :: { [Player]: Plot }

local function setOwnerBoard(index: number, text: string)
    local phys = Workspace:FindFirstChild("PhysicalMap")
    local pf = if phys then phys:FindFirstChild("PlotIsland_" .. tostring(index)) else nil
    local board = if pf then pf:FindFirstChild("OwnerBoard_" .. tostring(index)) else nil
    local surface = board and board:FindFirstChildOfClass("SurfaceGui")
    local lbl = surface and surface:FindFirstChildOfClass("TextLabel")
    if lbl then
        lbl.Text = text
    end
end

function PlotBuilder.build(): (Vector3, { Plot })
    local existing = Workspace:FindFirstChild("BrainrotWorld")
    if existing then
        existing:Destroy()
    end
    local root = Instance.new("Folder")
    root.Name, root.Parent = "BrainrotWorld", Workspace

    local hasPhysical = Workspace:FindFirstChild("PhysicalMap") ~= nil
    local bossCenter = AnchorUtil.pos("BossCenter", Vector3.new(0, 2.4, -320))
    if not hasPhysical then
        require(script.Parent.CosmicLighting)()
        WP.buildPlaza(root)
    end
    require(script.Parent.RouteLandmarks)(root)
    task.spawn(require(script.Parent.PlazaBoards), root)

    table.clear(plots)
    for i = 1, 6 do
        local ang = ((i - 1) / 6) * math.pi * 2
        local fallback = Vector3.new(math.cos(ang) * 102, 2.6, math.sin(ang) * 102)
        local origin = AnchorUtil.pos("PlotAnchor_" .. tostring(i), fallback)
        local folder = Instance.new("Folder")
        folder.Name, folder.Parent = "Plot" .. tostring(i), root
        if not hasPhysical then
            require(script.Parent.PlotIsland)(folder, origin)
            PlotDecor.decorate(folder, i, origin, ang)
            PlazaProps.buildIncubator(folder, origin + Vector3.new(-9, 1, -8))
        end
        table.insert(plots, {
            index = i,
            origin = origin,
            meteorZone = origin + Vector3.new(4, 2.4, 0),
            laneStart = origin + Vector3.new(-6, 1.8, 4),
            folder = folder,
            owner = nil,
        })
    end

    Players.PlayerRemoving:Connect(function(plr: Player)
        local plot = playerPlot[plr]
        if plot then
            local pets = plot.folder:FindFirstChild("Pets")
            if pets then
                pets:Destroy()
            end
            setOwnerBoard(plot.index, "PARCELA " .. tostring(plot.index))
            plot.owner, playerPlot[plr] = nil, nil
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
            p.owner, playerPlot[player] = player, p
            setOwnerBoard(p.index, "🏠 " .. string.upper(player.DisplayName))
            return p
        end
    end
    return nil
end

return PlotBuilder
