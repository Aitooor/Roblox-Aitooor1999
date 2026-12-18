--!strict
-- Pets (server): validates pet purchases/equips via Remotes and spawns a floating
-- 3D companion part with neon eyes that smoothly follows the player.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Catalog = require(ReplicatedStorage.Framework.Capability.Pets.Catalog)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Actions = require(script.Actions)
local Companion = require(script.Companion)
local PlayersModule = require(script.Players)
local State = require(script.State)
local Types = require(script.Types)

local Pets = { Id = "Pets" }
local DEFINITION = { Folder = "Pets", Events = { "State" }, Functions = { "Buy", "Equip" } }

function Pets.Init(ctx: any): any
    local remotes = ctx.Remotes.server(DEFINITION)
    local folder = Instance.new("Folder")
    folder.Name = "Pets"
    folder.Parent = Workspace
    local env: Types.Env = {
        catalog = Catalog.normalise(ctx.Config),
        persistence = ctx.get("Persistence"),
        economy = ctx.get("Economy"),
        folder = folder,
        stateEvent = remotes.State :: RemoteEvent,
        changed = Signal.new(),
        companions = {},
        equipped = {},
        sent = {},
        watched = {},
        assetKit = nil,
        kitConfig = nil,
    }
    local heartbeat = Companion.follow(env)
    PlayersModule.bind(env)
    Actions.bind(env, remotes)

    return {
        catalog = env.catalog,
        changed = env.changed,
        purchase = function(player: Player, id: string): (boolean, string?)
            return Actions.purchase(env, player, id)
        end,
        equip = function(player: Player, id: string): (boolean, string?)
            return Actions.equip(env, player, id)
        end,
        push = function(player: Player)
            State.push(env, player)
        end,
        folder = folder,
        heartbeat = heartbeat,
        setAssetKit = function(kit: any, config: any)
            env.assetKit = kit
            env.kitConfig = config
        end,
    }
end

function Pets.Start(ctx: any, api: any)
    local assetKit = ctx.get("AssetKit")
    if type(api) == "table" and type(api.setAssetKit) == "function" then
        api.setAssetKit(assetKit, ctx.Config)
    end
end

function Pets.Destroy(_ctx: any, api: any)
    if api.heartbeat then
        api.heartbeat:Disconnect()
    end
    if api.folder then
        api.folder:Destroy()
    end
end

return Pets
