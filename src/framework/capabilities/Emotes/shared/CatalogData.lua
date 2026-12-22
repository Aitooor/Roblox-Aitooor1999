--!strict
-- Default built-in emote entries shared by Catalog.

local function item(
    id: string,
    title: string,
    category: string,
    icon: string,
    accent: { number },
    cost: number,
    duration: number,
    loop: boolean
)
    return {
        Id = id,
        Title = title,
        Category = category,
        Icon = icon,
        Accent = accent,
        Cost = cost,
        Duration = duration,
        Loop = loop,
    }
end

return {
    item("Wave", "Saludo", "Social", "\u{1F44B}", { 73, 201, 255 }, 0, 1.6, false),
    item("JumpJoy", "Salto Feliz", "Fun", "\u{1F389}", { 255, 206, 56 }, 0, 1.4, false),
    item("DiscoDance", "Baile Disco", "Dance", "\u{1F57A}", { 232, 72, 164 }, 0, 0, true),
    item("Spin", "Tornado", "Fun", "\u{1F32A}\u{FE0F}", { 64, 224, 208 }, 100, 0, true),
    item("Floss", "Floss", "Dance", "\u{26A1}", { 255, 165, 38 }, 150, 0, true),
    item("VictoryPose", "Victoria", "Pose", "\u{1F3C6}", { 255, 215, 70 }, 250, 2.0, false),
    item("BrainrotVibe", "Brainrot", "Brainrot", "\u{1F9E0}", { 186, 85, 255 }, 350, 0, true),
    item("Griddy", "Griddy", "Dance", "\u{1F525}", { 255, 94, 77 }, 500, 0, true),
    item("Levitate", "Levitar", "Brainrot", "\u{1F6F8}", { 96, 255, 178 }, 750, 0, true),
    item("SigmaPose", "Sigma", "Brainrot", "\u{1F5FF}", { 148, 178, 255 }, 1000, 0, true),
}
