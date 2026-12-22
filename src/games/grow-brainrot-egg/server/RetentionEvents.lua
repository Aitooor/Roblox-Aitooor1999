--!strict
-- Mutant climate rotation, free Spin Wheel, and Playtime Reward milestones.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Climates = require(ReplicatedStorage.Games.GrowBrainrotEgg.Climates)
local PlayerState = require(script.Parent.PlayerState)

local RetentionEvents = {}
local rng = Random.new()
local current = Climates.at(os.time())
local PLAYTIME_MILESTONES = { 120, 300, 600, 900, 1500, 2700 }

function RetentionEvents.currentBonus(): number
    return current.mutBonus
end

function RetentionEvents.start(remotes: { [string]: RemoteEvent })
    task.spawn(function()
        while true do
            local c, remaining, featured = Climates.at(workspace:GetServerTimeNow())
            current = c
            -- Keep warm sunny daylight; only apply subtle shift without washing the ground pink.
            Lighting.ColorShift_Top = Color3.fromRGB(
                math.floor(255 * 0.72 + c.color[1] * 0.28),
                math.floor(244 * 0.72 + c.color[2] * 0.28),
                math.floor(214 * 0.72 + c.color[3] * 0.28)
            )
            remotes.ClimateSync:FireAllClients({
                id = c.id,
                nameKey = c.nameKey,
                mult = c.mutBonus,
                featured = featured,
            })
            task.wait(remaining)
        end
    end)

    require(script.Parent.DailyEvents)(remotes)
    local season = require(ReplicatedStorage.Games.GrowBrainrotEgg.Season)
    remotes.ClaimSeason.OnServerEvent:Connect(function(player: Player, tier: any, paid: any)
        if season.claim(PlayerState.get(player), tier, paid) then
            PlayerState.sync(player)
        end
    end)

    remotes.SpinWheel.OnServerEvent:Connect(function(player: Player)
        local p = PlayerState.get(player)
        if p.hasPaidCurrency and not require(script.Parent.PurchasePolicy).randomAllowed(player) then
            remotes.ToastMsg:FireClient(player, "Paid random items are unavailable.")
            return
        end
        local now = os.time()
        if p.freeSpins > 0 then
            p.freeSpins -= 1
        elseif now - p.lastSpin >= 900 then
            p.lastSpin = now
        else
            remotes.RobuxPrompt:FireClient(player, {
                itemId = "spins_x5",
                label = "spin_now",
                coinCost = 0,
                robuxPrice = 79,
            })
            return
        end
        local roll = rng:NextNumber()
        if roll < 0.08 then
            p.ownedAvatars[4] = true
            remotes.ToastMsg:FireClient(player, "WON: Banana Astronaut!")
        elseif roll < 0.30 then
            p.eggs.neon_egg = (p.eggs.neon_egg or 0) + 1
            remotes.ToastMsg:FireClient(player, "WON: +1 Neon Egg!")
        elseif roll < 0.60 then
            p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + 1
            remotes.ToastMsg:FireClient(player, "WON: +1 Crystal Egg!")
        else
            PlayerState.addCoins(player, 500)
            remotes.ToastMsg:FireClient(player, "WON: +500 Coins!")
        end
        PlayerState.sync(player)
    end)

    remotes.ClaimPlaytime.OnServerEvent:Connect(function(player: Player, idx: any)
        local slot = if type(idx) == "number" then math.floor(idx) else 0
        local req = PLAYTIME_MILESTONES[slot]
        local p = PlayerState.get(player)
        if not req or p.claimedPlaytime[slot] or (os.time() - p.joinTime) < req then
            return
        end
        p.claimedPlaytime[slot] = true
        PlayerState.addCoins(player, 250 * slot)
        p.freeSpins += 1
        if slot >= 4 then
            p.eggs.neon_egg = (p.eggs.neon_egg or 0) + 1
        end
        remotes.ToastMsg:FireClient(player, "Claimed Reward #" .. tostring(slot) .. "!")
        PlayerState.sync(player)
    end)
end

return RetentionEvents
