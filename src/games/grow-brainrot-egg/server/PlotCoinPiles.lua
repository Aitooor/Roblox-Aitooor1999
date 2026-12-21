--!strict
-- Spawns spinning 3D golden coin stacks (HeroCoinStack) inside each assigned player's personal plot.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local PlayerState = require(script.Parent.PlayerState)
local PlotBuilder = require(script.Parent.PlotBuilder)

local PlotCoinPiles = {}
local rng = Random.new()
local spinConn: RBXScriptConnection? = nil

local function attachCoinMesh(parent: BasePart)
    local palette = ServerStorage:FindFirstChild("MapPalette")
    local tpl = if palette then palette:FindFirstChild("HeroCoinStack") else nil
    if tpl and tpl:IsA("Model") then
        local m = tpl:Clone()
        m.Name = "CoinStack3D"
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
            end
        end
        m:PivotTo(parent.CFrame)
        m.Parent = parent
        parent.Transparency = 1
    end
    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range, light.Parent = Color3.fromRGB(255, 214, 62), 1.6, 10, parent
end

local function spawnPile(player: Player, origin: Vector3, amount: number, remotes: { [string]: RemoteEvent })
    local world = Workspace:FindFirstChild("BrainrotWorld") or Workspace
    local folder = world:FindFirstChild("PlotCoinPiles") or Instance.new("Folder")
    folder.Name, folder.Parent = "PlotCoinPiles", world

    local pile = Instance.new("Part")
    pile.Name, pile.Size = "CoinPile_" .. tostring(player.UserId), Vector3.new(3.2, 2.4, 3.2)
    pile.Color, pile.Material = Color3.fromRGB(255, 214, 62), Enum.Material.Neon
    pile.Anchored, pile.CanCollide = true, false
    pile.CFrame = CFrame.new(origin + Vector3.new(rng:NextNumber(-10, 10), 1.4, rng:NextNumber(-10, 10)))
    pile.Parent = folder
    attachCoinMesh(pile)

    local claimed = false
    pile.Touched:Connect(function(hit: BasePart)
        if claimed then
            return
        end
        if Players:GetPlayerFromCharacter(hit.Parent) ~= player then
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
    if not spinConn then
        local elapsed = 0
        spinConn = RunService.Heartbeat:Connect(function(dt: number)
            elapsed += dt
            local world = Workspace:FindFirstChild("BrainrotWorld")
            local folder = if world then world:FindFirstChild("PlotCoinPiles") else nil
            if not folder then
                return
            end
            for _, p in ipairs(folder:GetChildren()) do
                local vis = p:FindFirstChild("CoinStack3D")
                if p:IsA("BasePart") and vis and vis:IsA("Model") then
                    vis:PivotTo(
                        CFrame.new(p.Position + Vector3.new(0, math.sin(elapsed * 3) * 0.22, 0))
                            * CFrame.Angles(0, elapsed * 1.8, 0)
                    )
                end
            end
        end)
    end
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
                        spawnPile(
                            player,
                            plot.origin,
                            math.max(15, math.floor(15 + #p.creatures * 8 * (1 + p.rebirths))),
                            remotes
                        )
                    end
                end
            end
        end
    end)
end

return PlotCoinPiles
