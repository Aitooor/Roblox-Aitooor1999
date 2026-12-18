--!strict
-- Pure platform builder shared by infinite chunks and bounded islands.

local LayoutTypes = require("./LayoutTypes")

local LayoutPlatform = {}

function LayoutPlatform.build(random: () -> number, resolved: any, x: number, z: number): LayoutTypes.Platform
    return {
        X = x,
        Y = resolved.PlatformMinY + random() * (resolved.PlatformMaxY - resolved.PlatformMinY),
        Z = z,
        Radius = resolved.PlatformMinRadius + random() * (resolved.PlatformMaxRadius - resolved.PlatformMinRadius),
        Height = resolved.PlatformMinHeight + random() * (resolved.PlatformMaxHeight - resolved.PlatformMinHeight),
        Trees = math.floor(resolved.TreeMin + random() * (resolved.TreeMax - resolved.TreeMin + 1)),
    }
end

return LayoutPlatform
