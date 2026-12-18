--!strict
-- The fallback companion: a primitive body with neon eyes, built from the pet's colors.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Pets.Catalog)
local Types = require(script.Parent.Types)

local Primitive = {}

local function part(name: string, size: Vector3, color: { number }, material: Enum.Material): Part
    local instance = Instance.new("Part")
    instance.Name = name
    instance.Size = size
    instance.Color = Color3.fromRGB(color[1], color[2], color[3])
    instance.Material = material
    instance.Anchored = true
    instance.CanCollide = false
    instance.CanTouch = false
    instance.CanQuery = false
    instance.CastShadow = false
    return instance
end

function Primitive.build(env: Types.Env, player: Player, pet: Catalog.Pet, start: CFrame?): Types.Companion
    local model = Instance.new("Model")
    model.Name = `Pet_{player.UserId}`

    local size = pet.Size
    local body = part("Body", Vector3.new(size, size, size), pet.Color, Enum.Material.SmoothPlastic)
    body.Parent = model

    local eyeSize = Vector3.new(size * 0.2, size * 0.24, size * 0.12)
    local leftEye = part("LeftEye", eyeSize, pet.EyeColor, Enum.Material.Neon)
    leftEye.Parent = model
    local rightEye = part("RightEye", eyeSize, pet.EyeColor, Enum.Material.Neon)
    rightEye.Parent = model

    model.PrimaryPart = body
    model.Parent = env.folder

    return {
        model = model,
        body = body,
        leftEye = leftEye,
        rightEye = rightEye,
        isCustomModel = false,
        pet = pet,
        currentCFrame = start,
    }
end

return Primitive
