--!strict
-- Shared shapes of the Pets server capability.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Pets.Catalog)

export type Companion = {
    model: Model,
    body: Part?,
    leftEye: Part?,
    rightEye: Part?,
    isCustomModel: boolean,
    pet: Catalog.Pet,
    currentCFrame: CFrame?,
}

export type Env = {
    catalog: { Catalog.Pet },
    persistence: any,
    economy: any,
    folder: Folder,
    stateEvent: RemoteEvent,
    changed: any,
    companions: { [Player]: Companion },
    equipped: { [Player]: string? },
    sent: { [Player]: string },
    watched: { [Player]: { any } },
    assetKit: any,
    kitConfig: any,
}

return {}
