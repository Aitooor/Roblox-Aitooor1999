--!strict
-- AssetKit/server/Sanitizer: strips script descendants, unwraps single-Model
-- InsertService containers, and normalizes BasePart Anchored/CanCollide state.

local Sanitizer = {}

function Sanitizer.stripScripts(root: Instance)
    for _, desc in ipairs(root:GetDescendants()) do
        if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("ModuleScript") then
            desc:Destroy()
        end
    end
end

function Sanitizer.normalizePhysics(root: Instance, anchored: boolean, canCollide: boolean)
    if root:IsA("BasePart") then
        root.Anchored = anchored
        root.CanCollide = canCollide
    end
    for _, desc in ipairs(root:GetDescendants()) do
        if desc:IsA("BasePart") then
            desc.Anchored = anchored
            desc.CanCollide = canCollide
        end
    end
end

function Sanitizer.prepareModel(container: Model, key: string, anchored: boolean, canCollide: boolean): Model
    Sanitizer.stripScripts(container)

    local model: Model = container
    local children = container:GetChildren()
    if #children == 1 and children[1]:IsA("Model") then
        local inner = children[1] :: Model
        inner.Parent = nil
        container:Destroy()
        model = inner
    end

    model.Name = key
    Sanitizer.normalizePhysics(model, anchored, canCollide)
    return model
end

return Sanitizer
