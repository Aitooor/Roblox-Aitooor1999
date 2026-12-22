--!strict
-- Bright, configurable palette for simulator interfaces.
local Defaults = require("./ThemeDefaults")

local spec = Defaults.clone(Defaults.ARCADE_PURPLE)
spec.Background = { 17, 29, 57 }
spec.Surface = { 32, 82, 153 }
spec.Accent = { 73, 201, 255 }
spec.Muted = { 183, 212, 245 }
spec.Disabled = { 85, 104, 133 }
spec.Corner = 16
spec.StrokeThickness = 3

return spec
