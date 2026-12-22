--!strict
local Prompt = {}

function Prompt.attach(part: BasePart, action: string, title: string, callback: (Player) -> ())
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText, prompt.ObjectText = action, title
    prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.HoldDuration = 12, false, 0
    prompt.Parent = part
    prompt.Triggered:Connect(callback)
end

function Prompt.pad(parent: Instance, position: Vector3, color: Color3, name: string): BasePart
    local pad = Instance.new("Part")
    pad.Name, pad.Size, pad.Position = name, Vector3.new(7, 0.18, 7), position + Vector3.new(0, 0.75, 0)
    pad.Anchored, pad.CanCollide, pad.CanTouch, pad.CanQuery = true, false, false, false
    pad.Material, pad.Color, pad.Parent = Enum.Material.Neon, color, parent
    return pad
end

return Prompt
