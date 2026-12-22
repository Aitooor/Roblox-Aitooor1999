--!strict
-- Original miniature objects for the game's navigation buttons.
local p = require(script.Parent.IconParts)
local rgb, v = Color3.fromRGB, Vector3.new
local gold, ink, cream = rgb(255, 195, 46), rgb(55, 27, 93), rgb(255, 234, 178)
local Icon = {}

function Icon.build(kind: string): Model?
    local m = Instance.new("Model")
    if kind == "helmet" then
        p.ball(m, v(2.6, 2.6, 2.2), v(0, 0, 0), rgb(255, 91, 174))
        p.ball(m, v(2.3, 1.15, 0.8), v(0, 0.1, 0.88), ink)
        p.ball(m, v(1.95, 0.82, 0.5), v(0, 0.16, 1.18), rgb(60, 211, 255))
        p.ball(m, v(0.65, 0.19, 0.18), v(-0.4, 0.39, 1.4), cream)
        p.add(m, v(0.18, 0.75, 0.18), v(0.7, 1.18, 0), gold)
        p.ball(m, v(0.42, 0.42, 0.42), v(0.7, 1.56, 0), gold)
        p.add(m, v(1.6, 0.22, 0.6), v(0, -1.05, 0.28), gold)
    elseif kind == "book" then
        p.add(m, v(2.4, 2.8, 0.65), v(0, 0, 0), rgb(117, 60, 211))
        p.add(m, v(2.1, 2.45, 0.5), v(0.08, 0, 0.12), cream)
        p.add(m, v(2.3, 2.7, 0.16), v(0, 0, 0.43), rgb(160, 83, 255))
        p.add(m, v(0.22, 2.7, 0.2), v(-1.04, 0, 0.44), gold)
        p.add(m, v(0.8, 0.8, 0.14), v(0.15, 0.2, 0.56), gold).Orientation = v(0, 0, 45)
    elseif kind == "store" then
        p.add(m, v(2.7, 2.1, 1.2), v(0, -0.25, 0), rgb(255, 149, 36))
        p.add(m, v(2.05, 1.1, 0.12), v(0, -0.12, 0.64), rgb(64, 199, 255))
        p.add(m, v(2.95, 0.2, 1.55), v(0, 0.92, 0.05), gold)
        for i = 1, 5 do
            p.add(
                m,
                v(0.56, 0.46, 1.52),
                v((i - 3) * 0.57, 0.76, 0.12),
                if i % 2 == 0 then cream else rgb(255, 71, 133)
            )
        end
        p.ball(m, v(0.48, 0.48, 0.25), v(0, -0.1, 0.76), gold)
    elseif kind == "plot" then
        p.ball(m, v(3, 0.85, 2.5), v(0, -0.9, 0), rgb(118, 71, 47))
        p.ball(m, v(2.9, 0.56, 2.4), v(0, -0.55, 0), rgb(71, 220, 118))
        p.ball(m, v(2.1, 0.5, 1.65), v(0, -0.3, 0), rgb(177, 108, 61))
        p.ball(m, v(1.25, 1.85, 1.25), v(0, 0.48, 0), cream)
        p.ball(m, v(0.32, 0.35, 0.18), v(-0.3, 0.7, 0.55), gold)
    elseif kind == "auto" then
        p.ball(m, v(2.55, 2.55, 0.8), v(0, 0, 0), ink)
        for i = 0, 7 do
            local a = i * math.pi / 4
            p.add(m, v(0.5, 0.7, 0.6), v(math.sin(a) * 1.25, math.cos(a) * 1.25, 0), rgb(69, 225, 148)).Orientation =
                v(0, 0, -i * 45)
        end
        p.add(m, v(0.54, 1.8, 0.25), v(0.12, 0.24, 0.55), gold).Orientation = v(0, 0, -28)
        p.add(m, v(0.54, 1.25, 0.25), v(-0.12, -0.35, 0.55), gold).Orientation = v(0, 0, -28)
    else
        m:Destroy()
        return nil
    end
    return m
end

return Icon
