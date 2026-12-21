--!strict
-- Builds the lush multi-tier floating island foundation for a player plot.

local WP = require(script.Parent.WorldPrimitives)

return function(folder: Folder, origin: Vector3)
    local pad = WP.part(
        folder,
        "Pad",
        Vector3.new(36, 0.8, 36),
        origin,
        Color3.fromRGB(118, 108, 152),
        Enum.Material.Cobblestone
    )
    pad.TopSurface = Enum.SurfaceType.Smooth
    WP.part(
        folder,
        "GrassRim",
        Vector3.new(42, 0.9, 42),
        origin - Vector3.new(0, 0.25, 0),
        Color3.fromRGB(78, 198, 118),
        Enum.Material.Grass
    )
    WP.part(
        folder,
        "CliffA",
        Vector3.new(34, 5, 34),
        origin - Vector3.new(0, 2.6, 0),
        Color3.fromRGB(132, 122, 162),
        Enum.Material.Slate
    )
    WP.part(
        folder,
        "CliffB",
        Vector3.new(22, 5, 22),
        origin - Vector3.new(0, 7.2, 0),
        Color3.fromRGB(108, 98, 142),
        Enum.Material.Slate
    )
end
