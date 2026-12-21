--!strict
-- MapKit (server): builds grounded reusable stalls and modular plaza landmarks.

local PlazaLayout = require(script.PlazaLayout)
local StallBuilder = require(script.StallBuilder)

local MapKit = { Id = "MapKit" }

function MapKit.Init(ctx: any): any
    local stalls = if ctx and ctx.Config and ctx.Config.MapKit then ctx.Config.MapKit.Stalls else nil
    return {
        buildStalls = function(list: any?, parent: Instance?)
            return PlazaLayout.buildStalls(list or stalls, parent)
        end,
        buildStall = StallBuilder.build,
    }
end

return MapKit
