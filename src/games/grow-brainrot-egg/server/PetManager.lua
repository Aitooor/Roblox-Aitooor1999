--!strict
-- Server-authoritative handler for Equip Best 12 and Sell Weak Pets actions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PetSort = require(ReplicatedStorage.Games.GrowBrainrotEgg.PetSort)
local CreatureSpawn = require(script.Parent.CreatureSpawn)
local PlayerState = require(script.Parent.PlayerState)
local Confirm = require(script.Parent.ConfirmAction)

local PetManager = {}

local function equipBest(player: Player, remotes: { [string]: RemoteEvent })
    local p = PlayerState.get(player)
    p.creatures = PetSort.sortBest(p.creatures)
    CreatureSpawn.refresh(player, p.creatures)
    local shown = math.min(PetSort.DEFAULT_KEEP, #p.creatures)
    remotes.ToastMsg:FireClient(player, string.format("Equipped best %d pets!", shown))
    PlayerState.sync(player)
end

local function sellWeak(player: Player, remotes: { [string]: RemoteEvent })
    local p = PlayerState.get(player)
    local kept, soldCount, payout = PetSort.pruneWeak(p.creatures, PetSort.DEFAULT_KEEP)
    if soldCount == 0 then
        remotes.ToastMsg:FireClient(player, "No weak normal pets to sell!")
        return
    end
    local signature = PetSort.signature(p.creatures)
    local after = table.clone(p)
    after.creatures = kept
    local loss = PlayerState.cpsOf(p) - PlayerState.cpsOf(after)
    Confirm.ask(player, remotes, {
        kind = "sell",
        count = soldCount,
        payout = payout,
        loss = loss,
        cost = 0,
        balance = p.coins,
    }, function()
        if PetSort.signature(p.creatures) ~= signature then
            remotes.ToastMsg:FireClient(player, "El inventario cambió. Revisa la venta de nuevo.")
            return
        end
        p.creatures = kept
        CreatureSpawn.refresh(player, p.creatures)
        PlayerState.addCoins(player, payout)
        remotes.ToastMsg:FireClient(player, string.format("Vendidas %d mascotas por %d monedas", soldCount, payout))
        PlayerState.sync(player)
    end)
end

function PetManager.start(remotes: { [string]: RemoteEvent })
    remotes.ManagePets.OnServerEvent:Connect(function(player: Player, action: any)
        if type(action) ~= "string" then
            return
        end
        if action == "equip_best" then
            equipBest(player, remotes)
        elseif action == "sell_weak" then
            sellWeak(player, remotes)
        end
    end)
end

return PetManager
