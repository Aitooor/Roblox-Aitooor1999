--!strict
-- Server-validated teleport between Central Plaza and a player's private plot (R15-morph safe).

local PlotBuilder = require(script.Parent.PlotBuilder)

local PlotTeleport = {}
local PLAZA_CF = CFrame.new(0, 5.5, 22)

function PlotTeleport.start(remotes: { [string]: RemoteEvent })
    local cooldown: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
    remotes.TeleportPlot.OnServerEvent:Connect(function(player: Player, dest: any)
        if dest ~= "plaza" and dest ~= "plot" then
            return
        end
        local now = os.clock()
        if (cooldown[player] or 0) > now then
            return
        end
        local char = player.Character
        local root = if char then char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart else nil
        if not (char and root and root:IsA("BasePart")) then
            return
        end
        cooldown[player] = now + 0.45
        if dest == "plaza" then
            root.CFrame = PLAZA_CF
            return
        end
        local plot = PlotBuilder.assign(player)
        if plot then
            root.CFrame = CFrame.new(plot.origin + Vector3.new(0, 4.5, 0))
        end
    end)
end

return PlotTeleport
