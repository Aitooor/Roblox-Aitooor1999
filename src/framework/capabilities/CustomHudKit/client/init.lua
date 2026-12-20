--!strict
-- CustomHudKit (client): exposes theme-agnostic UI factory primitives.

local Primitives = require(script.Primitives)

local CustomHudKit = { Id = "CustomHudKit" }

function CustomHudKit.Init(_ctx: any): any
    return {
        rgb = Primitives.rgb,
        u = Primitives.u,
        new = Primitives.new,
        round = Primitives.round,
        frame = Primitives.frame,
        label = Primitives.label,
        button = Primitives.button,
        tween = Primitives.tween,
    }
end

return CustomHudKit
