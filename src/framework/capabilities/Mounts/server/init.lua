--!strict
-- Mounts (server): unlocks mounts and equips welded hover-pads with speed/jump bonuses.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Garage = require(ReplicatedStorage.Framework.Capability.Mounts.Garage)
local HoverPad = require(script.HoverPad)

local Mounts = { Id = "Mounts" }
local DEFINITION = { Folder = "Mounts", Events = { "State" }, Functions = { "Equip" } }

function Mounts.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local catalog = Garage.catalog(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent, equipFn = remotes.State :: RemoteEvent, remotes.Equip :: RemoteFunction

    local ownedByPlayer: { [Player]: { [string]: boolean } } = {}
    local equippedByPlayer: { [Player]: string? } = {}
    local watched: { [Player]: { any } } = {}

    local function push(player: Player)
        local owned = ownedByPlayer[player] or {}
        stateEvent:FireClient(player, {
            Mounts = Garage.snapshot(catalog, owned, equippedByPlayer[player]),
            Coins = economy.get(player),
        })
    end

    local function attachPlayer(player: Player)
        if ownedByPlayer[player] then
            return
        end
        ownedByPlayer[player] = {}
        push(player)
        local c1 = economy.changed:connect(function(p: Player)
            if p == player then
                push(player)
            end
        end)
        local c2 = player.CharacterAdded:Connect(function()
            local eqId = equippedByPlayer[player]
            local mount = if eqId then Garage.getMount(catalog, eqId) else nil
            if mount then
                task.defer(HoverPad.equip, player, mount)
            end
        end)
        watched[player] = { c1, c2 }
    end
    for _, player in ipairs(Players:GetPlayers()) do
        attachPlayer(player)
    end
    local addedConn = Players.PlayerAdded:Connect(attachPlayer)
    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        HoverPad.unequip(player)
        ownedByPlayer[player], equippedByPlayer[player] = nil, nil
        HoverPad.disconnect(watched[player])
        watched[player] = nil
    end)

    equipFn.OnServerInvoke = function(player: Player, id: any): (boolean, string?)
        local mount = if type(id) == "string" then Garage.getMount(catalog, id) else nil
        if not mount then
            return false, "unknown mount"
        end
        local owned = ownedByPlayer[player] or {}
        ownedByPlayer[player] = owned
        if not owned[mount.Id] then
            local ok, reason = Garage.canUnlock(owned, economy.get(player), mount)
            if not ok then
                return false, reason
            end
            economy.add(player, -mount.Cost, "mount")
            owned[mount.Id] = true
        elseif equippedByPlayer[player] == mount.Id then
            equippedByPlayer[player] = nil
            HoverPad.unequip(player)
            push(player)
            return true, nil
        end
        equippedByPlayer[player] = mount.Id
        HoverPad.equip(player, mount)
        push(player)
        return true, nil
    end
    return { addedConn = addedConn, removingConn = removingConn, watched = watched }
end

function Mounts.Destroy(_ctx: any, api: any)
    api.addedConn:Disconnect()
    api.removingConn:Disconnect()
    for player, conns in pairs(api.watched) do
        HoverPad.unequip(player)
        HoverPad.disconnect(conns)
    end
end

return Mounts
