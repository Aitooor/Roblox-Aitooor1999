--!strict
-- Game adapter for the shared simulator theme and UI components.
local shared = game.ReplicatedStorage.Framework.Capability.Ui
local kit = script.Parent.Parent.Parent.Framework.Capability.Ui
local colors = require(shared.SimulatorTheme)
local visual = require(kit.Visual)
local responsive = require(kit.Responsive)
local modal = require(kit.ModalSurface)

local UiTheme = {}
local function color(rgb: { number }): Color3
    return Color3.fromRGB(rgb[1], rgb[2], rgb[3])
end

UiTheme.BG_DARK = color(colors.Background)
UiTheme.BG_TOP = color(colors.Surface)
UiTheme.BORDER = color(colors.Accent)
UiTheme.CLOSE_RED = Color3.fromRGB(224, 62, 86)
UiTheme.GOLD = Color3.fromRGB(255, 206, 56)
UiTheme.GREEN = Color3.fromRGB(42, 190, 123)
UiTheme.TEXT = color(colors.Text)
UiTheme.corner = function(parent: Instance, radius: number?)
    visual.corner(parent, radius or colors.Corner)
end
UiTheme.stroke = function(parent: Instance, tint: Color3?, thickness: number?)
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color, stroke.Thickness, stroke.Parent = tint or UiTheme.BORDER, thickness or colors.StrokeThickness, parent
end
UiTheme.gloss = visual.gloss
UiTheme.feedback = visual.feedback
UiTheme.responsiveScale = responsive

function UiTheme.pillButton(parent: Instance, text: string, tint: Color3, pos: UDim2, size: UDim2): TextButton
    local button = Instance.new("TextButton")
    button.Text, button.Position, button.Size = text, pos, size
    button.BackgroundColor3, button.TextColor3 = tint, UiTheme.TEXT
    button.Font, button.TextScaled, button.AutoButtonColor = Enum.Font.GothamBlack, true, false
    button.TextStrokeTransparency, button.TextStrokeColor3 = 0.35, Color3.fromRGB(18, 12, 36)
    button.Parent = parent
    visual.corner(button, 12)
    visual.stroke(button, tint:Lerp(Color3.new(1, 1, 1), 0.38), 3)
    visual.gloss(button, tint)
    visual.feedback(button)
    return button
end

function UiTheme.modalShell(parent: ScreenGui, title: string, onClose: () -> ()): Frame
    local shell = modal(parent, title, onClose, {
        dark = UiTheme.BG_DARK,
        surface = UiTheme.BG_TOP,
        border = UiTheme.BORDER,
        close = UiTheme.CLOSE_RED,
        text = UiTheme.TEXT,
    })
    shell.Size = UDim2.fromOffset(700, 420)
    return shell
end

return UiTheme
