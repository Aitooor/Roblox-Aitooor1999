--!strict
-- One set of Pueblo controls. Modes retain their own accent and game events.
local Hud = {
    Ink = "141329",
    Cream = "fff5dc",
    Gold = "ffcd4d",
    Mint = "65ffda",
    Danger = "fa394b",
    Exit = "SALIR",
    Levels = table.freeze({ "Fácil", "Normal", "Difícil" }),
    LevelColors = table.freeze({ "63f4b8", "ffd35a", "ff7c83" }),
}

function Hud.inMinigame(player: Player): boolean
    return player:GetAttribute("EnCiudad") == true or player:GetAttribute("EnCeredy") == true
end

function Hud.voteOutline(button: GuiButton): UIStroke
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = Color3.new(1, 1, 1)
    stroke.Thickness = 3
    stroke.Enabled = false
    stroke.Parent = button
    return stroke
end

return table.freeze(Hud)
