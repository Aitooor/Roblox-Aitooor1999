--!strict
-- Safe cloner for PBR meshes in ReplicatedStorage.GameMeshes without destroying multi-part colors.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MeshHelper = {}

function MeshHelper.find(name: string): Instance?
    local folder = ReplicatedStorage:FindFirstChild("GameMeshes")
    return if folder then folder:FindFirstChild(name) else nil
end

function MeshHelper.clone(name: string, parent: Instance, cf: CFrame, tint: Color3?, scale: number?): Instance?
    local template = MeshHelper.find(name)
    if not template then
        return nil
    end
    local copy = template:Clone()
    for _, d in ipairs(copy:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Anchored = true
            d.CanCollide, d.CanTouch, d.CanQuery = false, false, false
            if tint and d:GetAttribute("Tintable") == true and not d:FindFirstChildOfClass("SurfaceAppearance") then
                d.Color = tint
            end
        end
    end
    if copy:IsA("BasePart") then
        copy.Anchored = true
        copy.CanCollide, copy.CanTouch, copy.CanQuery = false, false, false
        copy.CFrame = cf
        if scale and scale ~= 1 then
            copy.Size *= scale
        end
        if tint and not copy:FindFirstChildOfClass("SurfaceAppearance") then
            copy.Color = tint
        end
    elseif copy:IsA("Model") then
        if scale and scale ~= 1 then
            pcall(function()
                copy:ScaleTo(copy:GetScale() * scale)
            end)
        end
        copy:PivotTo(cf)
    end
    copy.Parent = parent
    return copy
end

return MeshHelper
