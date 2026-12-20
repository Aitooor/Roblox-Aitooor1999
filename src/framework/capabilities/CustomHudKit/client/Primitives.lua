--!strict
-- CustomHudKit UI primitive builders (theme-agnostic, zero overlays).

local TweenService = game:GetService("TweenService")

local Primitives = {}
local rgb = Color3.fromHex
local u = UDim2.fromScale

Primitives.rgb = rgb
Primitives.u = u

function Primitives.new(cls: string, parent: Instance?, props: { [string]: any }): any
    local inst: any = Instance.new(cls)
    for key, value in props do
        inst[key] = value
    end
    inst.Parent = parent
    return inst
end

function Primitives.round(inst: Instance, radius: number?): any
    Primitives.new("UICorner", inst, { CornerRadius = UDim.new(0, radius or 10) })
    return inst
end

function Primitives.frame(
    parent: Instance?,
    x: number,
    y: number,
    w: number,
    h: number,
    hex: string?,
    alpha: number?
): Frame
    return Primitives.new("Frame", parent, {
        Position = u(x, y),
        Size = u(w, h),
        BackgroundColor3 = rgb(hex or "141329"),
        BackgroundTransparency = alpha or 0,
        BorderSizePixel = 0,
    })
end

function Primitives.label(
    parent: Instance?,
    text: string,
    x: number,
    y: number,
    w: number,
    h: number,
    hex: string?,
    font: Enum.Font?,
    binder: ((TextLabel, string) -> ())?
): TextLabel
    local lbl: TextLabel = Primitives.new("TextLabel", parent, {
        Text = text,
        Position = u(x, y),
        Size = u(w, h),
        TextColor3 = rgb(hex or "fff5dc"),
        BackgroundTransparency = 1,
        TextScaled = true,
        Font = font or Enum.Font.GothamBlack,
    })
    Primitives.new("UITextSizeConstraint", lbl, { MaxTextSize = 120 })
    if binder then
        binder(lbl, text)
    end
    return lbl
end

function Primitives.button(
    parent: Instance?,
    text: string,
    x: number,
    y: number,
    w: number,
    h: number,
    bgHex: string,
    fgHex: string?,
    binder: ((TextLabel, string) -> ())?
): (TextButton, TextLabel)
    local btn: TextButton = Primitives.round(Primitives.new("TextButton", parent, {
        Text = "",
        Position = u(x, y),
        Size = u(w, h),
        BackgroundColor3 = rgb(bgHex),
        BorderSizePixel = 0,
    }))
    local lbl = Primitives.label(btn, text, 0.04, 0.2, 0.92, 0.6, fgHex, nil, binder)
    return btn, lbl
end

function Primitives.tween(obj: Instance, duration: number, props: { [string]: any })
    TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quad), props):Play()
end

return Primitives
