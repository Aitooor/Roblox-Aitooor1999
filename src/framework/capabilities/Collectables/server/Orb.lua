--!strict
-- One orb: its Instances, and the single claim rule behind both doors (prompt and touch).

local Workspace = game:GetService("Workspace")

local Claimer = require(script.Parent.Claimer)
local Types = require(script.Parent.Types)

type Record = Types.Record

local COMMON = Color3.fromRGB(120, 220, 255)
local RARE = Color3.fromRGB(255, 120, 220)

local Orb = {}

local function build(where: any): (BasePart, ProximityPrompt)
    local part = Instance.new("Part")
    part.Name = where.Name
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.new(3, 3, 3)
    part.Position = Vector3.new(where.X, where.Y, where.Z)
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CastShadow = false
    part.Material = Enum.Material.Neon
    part.Color = if where.Rare then RARE else COMMON
    part.Parent = Workspace

    local light = Instance.new("PointLight")
    light.Color = part.Color
    light.Range = 14
    light.Brightness = 2
    light.Shadows = false
    light.Parent = part

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = if where.Rare then "Collect rare orb" else "Collect orb"
    prompt.ObjectText = `+{where.Value}`
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = part
    return part, prompt
end

function Orb.make(env: Types.Env, where: any): Record
    local part, prompt = build(where)
    local record: Record = {
        part = part,
        prompt = prompt,
        base = part.Position,
        -- The caller decides the phase, so a chunk rebuilt later bobs the same way.
        phase = where.Phase or (#env.items * 1.7),
        value = where.Value,
        active = true,
    }

    Claimer.bind(env, record)
    table.insert(env.items, record)
    return record
end

function Orb.forget(items: { Record }, record: Record)
    local at = table.find(items, record)
    if at then
        table.remove(items, at)
    end
    record.part:Destroy()
end

return Orb
