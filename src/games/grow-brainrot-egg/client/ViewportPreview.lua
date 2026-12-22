--!strict
-- Reusable live 3D ViewportFrame preview with shared RenderStepped rotation loop.

local RunService = game:GetService("RunService")
local buildModel = require(script.Parent.ViewportModel)

export type PreviewSpec = {
    kind: "avatar"
        | "egg"
        | "tool"
        | "pet"
        | "chest"
        | "crystal"
        | "meteor"
        | "tree"
        | "helmet"
        | "book"
        | "store"
        | "plot"
        | "auto",
    id: any,
    color: Color3?,
}

local ViewportPreview = {}
local active: { { vp: ViewportFrame, model: Model, baseCf: CFrame, angle: number, pet: boolean } } = {}
local loopBound = false

local function startLoop()
    if loopBound then
        return
    end
    loopBound = true
    RunService.RenderStepped:Connect(function(dt: number)
        for i = #active, 1, -1 do
            local item = active[i]
            if not item.vp.Parent then
                table.remove(active, i)
            elseif item.vp.Visible and item.vp:IsDescendantOf(game) then
                local screen = item.vp:FindFirstAncestorOfClass("ScreenGui")
                if screen and screen:GetAttribute("ReducedEffects") then
                    continue
                end
                local ancestor = item.vp.Parent
                local visible = true
                while ancestor do
                    if ancestor:IsA("GuiObject") and not ancestor.Visible then
                        visible = false
                        break
                    end
                    ancestor = ancestor.Parent
                end
                if not visible then
                    continue
                end
                item.angle += dt * 1.15
                local yaw = if item.pet then math.sin(item.angle) * 0.23 else item.angle
                item.model:PivotTo(item.baseCf * CFrame.Angles(0, yaw, 0))
            end
        end
    end)
end

function ViewportPreview.attach(parent: Instance, spec: PreviewSpec, size: UDim2, pos: UDim2): ViewportFrame
    local vp = Instance.new("ViewportFrame")
    vp.Size, vp.Position, vp.BackgroundTransparency = size, pos, 1
    vp.Ambient, vp.LightColor = Color3.fromRGB(190, 195, 225), Color3.new(1, 1, 1)
    vp.LightDirection, vp.ZIndex, vp.Parent = Vector3.new(-1, -2, -1), 3, parent

    local wm = Instance.new("WorldModel")
    wm.Parent = vp
    local model = buildModel(spec.kind, spec.id, spec.color)
    model.Parent = wm
    local cf, box = model:GetBoundingBox()
    local dist = math.max(box.X, box.Y, box.Z, 1.5) * 1.45
    local cam = Instance.new("Camera")
    if spec.kind == "pet" then
        cam.FieldOfView = 52
    end
    cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0, box.Y * 0.14, dist), cf.Position)
    cam.Parent, vp.CurrentCamera = vp, cam

    local icon = spec.kind == "book"
        or spec.kind == "store"
        or spec.kind == "plot"
        or spec.kind == "auto"
        or spec.kind == "helmet"
    if icon then
        cam.FieldOfView = 55
        cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.22 * dist, box.Y * 0.14, dist * 0.85), cf.Position)
    end
    table.insert(active, {
        vp = vp,
        model = model,
        baseCf = model:GetPivot(),
        angle = 0,
        pet = spec.kind == "pet" or icon,
    })
    startLoop()
    return vp
end

return ViewportPreview
