--!strict
-- Wires physical coin/rebirth ZoneGate barriers (Zone 2 Crystal Canyon, Zone 3 Boss Crater).

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local AnchorUtil = require(script.Parent.AnchorUtil)
local PlayerState = require(script.Parent.PlayerState)

local ZoneGates = {}
local debounce: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

local GATES = {
    {
        id = 2,
        name = "ZoneGate_2",
        cost = 1500,
        rebirth = 1,
        title = "CAÑÓN CRISTAL",
        target = Vector3.new(0, 6, -196),
    },
    {
        id = 3,
        name = "ZoneGate_3",
        cost = 10000,
        rebirth = 2,
        title = "CRÁTER DEL JEFE",
        target = Vector3.new(0, 6, -296),
    },
}

local function tryEnter(plr: Player, g: any, remotes: { [string]: RemoteEvent })
    if (debounce[plr] or 0) > os.clock() then
        return
    end
    debounce[plr] = os.clock() + 0.8
    local p: any = PlayerState.get(plr)
    p.unlockedZones = if type(p.unlockedZones) == "table" then p.unlockedZones else {}
    local key = "z" .. tostring(g.id)
    local unlocked = p.unlockedZones[key] == true or p.rebirths >= g.rebirth
    if not unlocked and p.coins >= g.cost then
        p.coins -= g.cost
        p.unlockedZones[key], unlocked = true, true
        PlayerState.sync(plr)
        remotes.ToastMsg:FireClient(plr, `¡Desbloqueaste {g.title}!`)
    end
    if unlocked then
        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if hrp then
            hrp.CFrame = CFrame.new(g.target)
        end
    else
        remotes.ToastMsg:FireClient(plr, `Necesitas 💰 {g.cost} o R{g.rebirth} para {g.title}`)
    end
end

function ZoneGates.start(remotes: { [string]: RemoteEvent })
    local phys = Workspace:FindFirstChild("PhysicalMap")
    for _, g in ipairs(GATES) do
        local barrier = if phys then phys:FindFirstChild("ZoneGateBarrier_" .. tostring(g.id)) else nil
        if barrier and barrier:IsA("BasePart") then
            local pp = barrier:FindFirstChildOfClass("ProximityPrompt") or Instance.new("ProximityPrompt")
            pp.ActionText, pp.ObjectText, pp.HoldDuration = `Entrar ({g.cost} 💰 / R{g.rebirth})`, g.title, 0
            pp.RequiresLineOfSight, pp.MaxActivationDistance, pp.Parent = false, 18, barrier
            pp.Triggered:Connect(function(plr: Player)
                tryEnter(plr, g, remotes)
            end)
            barrier.Touched:Connect(function(hit: BasePart)
                local plr = Players:GetPlayerFromCharacter(hit.Parent)
                if plr then
                    tryEnter(plr, g, remotes)
                end
            end)
        else
            local pos = AnchorUtil.pos(g.name, g.target)
            local pad = Instance.new("Part")
            pad.Name, pad.Size, pad.Anchored, pad.Position = "Pad_" .. g.name, Vector3.new(8, 0.5, 8), true, pos
            pad.Parent = Workspace
            pad.Touched:Connect(function(hit: BasePart)
                local plr = Players:GetPlayerFromCharacter(hit.Parent)
                if plr then
                    tryEnter(plr, g, remotes)
                end
            end)
        end
    end
end

return ZoneGates
