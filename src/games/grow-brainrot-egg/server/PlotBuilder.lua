--!strict
-- Builds the Cosmic Plaza and 6 private plots, and assigns plots per player.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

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
    require(script.Parent.CosmicLighting)()
    WP.buildPlaza(root)
    task.spawn(require(script.Parent.PlazaBoards), root)

    table.clear(plots)
    for i = 1, 6 do
        local ang = ((i - 1) / 6) * math.pi * 2
        local origin = Vector3.new(math.cos(ang) * 76, 0.8, math.sin(ang) * 76)
        local folder = Instance.new("Folder")
        folder.Name = "Plot" .. tostring(i)
        folder.Parent = root
        local pad = WP.part(folder, "Pad", Vector3.new(36, 0.8, 36), origin, Color3.fromRGB(36, 28, 78))
        local inc = WP.part(
            folder,
            "Incubator",
            Vector3.new(7, 1.4, 7),
            origin + Vector3.new(-9, 1, -8),
            Color3.fromRGB(188, 136, 255),
            Enum.Material.Neon
        )
        WP.sign(inc, "INCUBATOR", Color3.fromRGB(255, 255, 255))
        WP.sign(pad, "PLOT " .. tostring(i), Color3.fromRGB(188, 136, 255))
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
    return Vector3.new(0, 4.5, 0), plots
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
