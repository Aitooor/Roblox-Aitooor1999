--!strict
-- Spawns glowing collectible coin piles inside each assigned player's personal plot.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local PlayerState = require(script.Parent.PlayerState)
local PlotBuilder = require(script.Parent.PlotBuilder)

local PlotCoinPiles = {}
local rng = Random.new()

local function spawnPile(player: Player, origin: Vector3, amount: number, remotes: { [string]: RemoteEvent })
    local world = Workspace:FindFirstChild("BrainrotWorld") or Workspace
    local folder = world:FindFirstChild("PlotCoinPiles") or Instance.new("Folder")
    folder.Name, folder.Parent = "PlotCoinPiles", world

    local pile = Instance.new("Part")
    pile.Name, pile.Shape, pile.Size =
        "CoinPile_" .. tostring(player.UserId), Enum.PartType.Cylinder, Vector3.new(0.8, 2.8, 2.8)
    pile.Color, pile.Material = Color3.fromRGB(255, 214, 62), Enum.Material.Neon
    pile.Anchored, pile.CanCollide = true, false
    pile.CFrame = CFrame.new(origin + Vector3.new(rng:NextNumber(-10, 10), 0.7, rng:NextNumber(-10, 10)))
        * CFrame.Angles(0, 0, math.pi / 2)
    pile.Parent = folder

    local claimed = false
    pile.Touched:Connect(function(hit: BasePart)
        if claimed then
            return
        end
        local plr = Players:GetPlayerFromCharacter(hit.Parent)
        if plr ~= player then
            return
        end
        claimed = true
        PlayerState.addCoins(player, amount)
        remotes.HitVfx:FireClient(player, pile.Position, amount, "gold", true, false)
        PlayerState.sync(player)
        pile:Destroy()
    end)
end

function PlotCoinPiles.start(remotes: { [string]: RemoteEvent })
    task.spawn(function()
        while true do
            task.wait(8)
            for _, player in ipairs(Players:GetPlayers()) do
                local plot = PlotBuilder.assign(player)
                if plot then
                    local world = Workspace:FindFirstChild("BrainrotWorld")
                    local folder = if world then world:FindFirstChild("PlotCoinPiles") else nil
                    local count = 0
                    if folder then
                        for _, c in ipairs(folder:GetChildren()) do
                            if c.Name == "CoinPile_" .. tostring(player.UserId) then
                                count += 1
                            end
                        end
                    end
                    if count < 5 then
                        local p = PlayerState.get(player)
                        local reward = math.max(15, math.floor(15 + #p.creatures * 8 * (1 + p.rebirths)))
                        spawnPile(player, plot.origin, reward, remotes)
                    end
                end
            end
        end
    end)
end

return PlotCoinPiles
