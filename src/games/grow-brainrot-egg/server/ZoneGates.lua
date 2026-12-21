--!strict
-- Physical unlock floor pads at each wooden bridge leading to Rebirth progression zones.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local RebirthZones = require(ReplicatedStorage.Games.GrowBrainrotEgg.RebirthZones)
local PlayerState = require(script.Parent.PlayerState)

local ZoneGates = {}
local v, rgb = Vector3.new, Color3.fromRGB
local debounce: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

function ZoneGates.start(remotes: { [string]: RemoteEvent })
    local world = Workspace:FindFirstChild("BrainrotWorld") or Workspace
    local root = world:FindFirstChild("FloorPads") or Instance.new("Folder")
    root.Name, root.Parent = "FloorPads", world

    for i, z in ipairs(RebirthZones.list()) do
        local ang = math.rad(z.angleDeg)
        local dir = v(math.cos(ang), 0, math.sin(ang))
        local pad = Instance.new("Part")
        pad.Name = "Pad_Zone_" .. tostring(i + 1)
        pad.Size, pad.Anchored = v(7.2, 0.45, 7.2), true
        pad.Position = dir * 52 + v(0, 2.0, 0)
        pad.Color = rgb(z.color[1], z.color[2], z.color[3])
        pad.Material, pad.Parent = Enum.Material.SmoothPlastic, root

        local sg = Instance.new("SurfaceGui")
        sg.Face, sg.Parent = Enum.NormalId.Top, pad
        local lbl = Instance.new("TextLabel")
        lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(0.92, 0.85), 1
        lbl.Position, lbl.Font, lbl.TextScaled = UDim2.fromScale(0.04, 0.08), Enum.Font.GothamBlack, true
        lbl.TextColor3, lbl.TextStrokeTransparency = Color3.new(1, 1, 1), 0.12
        lbl.Text, lbl.Parent = `ZONE {i + 1}\nR{z.reqRebirths} • x{z.mult}`, sg

        pad.Touched:Connect(function(hit: BasePart)
            local plr = Players:GetPlayerFromCharacter(hit.Parent)
            if not plr or (debounce[plr] or 0) > os.clock() then
                return
            end
            debounce[plr] = os.clock() + 1.0
            local p = PlayerState.get(plr)
            if p.rebirths >= z.reqRebirths then
                local char = plr.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
                if hrp then
                    hrp.CFrame = CFrame.new(dir * 108 + v(0, 5, 0))
                    remotes.ToastMsg:FireClient(plr, `Welcome to {z.title}!`)
                end
            else
                remotes.ToastMsg:FireClient(plr, `Need Rebirth {z.reqRebirths} for {z.title}!`)
            end
        end)
    end
end

return ZoneGates
