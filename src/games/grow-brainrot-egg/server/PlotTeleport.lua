--!strict
-- Server-validated teleport between Central Plaza and a player's private plot.

local PlotBuilder = require(script.Parent.PlotBuilder)

local PlotTeleport = {}
local PLAZA_CF = CFrame.new(0, 5, 18)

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
        if not char or not char.PrimaryPart then
            return
        end
        cooldown[player] = now + 0.5
        if dest == "plaza" then
            char:PivotTo(PLAZA_CF)
            return
        end
        local plot = PlotBuilder.assign(player)
        if plot then
            char:PivotTo(CFrame.new(plot.origin + Vector3.new(0, 4, -12)))
        end
    end)
end

return PlotTeleport
