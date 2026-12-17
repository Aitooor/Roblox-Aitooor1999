--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Path = require(ReplicatedStorage.Framework.Capability.TowerDefense.Path)
local Push = require(script.Parent.Push)
local Types = require(script.Parent.Types)
local Vec = require(script.Parent.Vec)

local Towers = {}

local function towerColor(id: string): Color3
    if id == "Sniper" then
        return Color3.fromRGB(255, 196, 64)
    elseif id == "Frost" then
        return Color3.fromRGB(110, 225, 255)
    end
    return Color3.fromRGB(255, 96, 96)
end

local function firstOpenPad(state: Types.State): number?
    for i = 1, #Path.TowerPads do
        if state.occupied[i] == nil then
            return i
        end
    end
    return nil
end

function Towers.place(state: Types.State, player: Player, towerId: string, padIndex: number?): (boolean, string?)
    local targetPad = if padIndex ~= nil then padIndex else firstOpenPad(state)
    if targetPad == nil then
        return false, "no open pads"
    end
    local def = Path.getTower(towerId)
    local coins = state.economy.get(player)
    local ok, reason = Path.canPlace(targetPad, state.occupied, coins, def)
    if not ok or def == nil then
        return false, reason
    end

    state.economy.add(player, -def.Cost, "tower_place")

    local padPos = Vec.toVector3(Path.TowerPads[targetPad])
    local part = Instance.new("Part")
    part.Name = `Tower_{def.Id}_{targetPad}`
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.SmoothPlastic
    part.Color = towerColor(def.Id)
    part.Size = Vector3.new(3, 5, 3)
    part.Position = padPos + Vector3.new(0, 2.9, 0)
    part.Parent = state.arena

    local padPart = state.padParts[targetPad]
    if padPart then
        padPart.Color = Color3.fromRGB(120, 130, 150)
    end

    state.occupied[targetPad] = {
        padIndex = targetPad,
        tower = def,
        owner = player,
        part = part,
        cooldown = 0,
    }
    Push.all(state)
    return true, nil
end

return Towers
