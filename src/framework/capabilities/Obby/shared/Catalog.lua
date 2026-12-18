--!strict
-- Reads the configured course, falling back to the default pieces.

local Checkpoints = require("./Checkpoints")
local Defaults = require("./Defaults")
local Parts = require("./Parts")
local Types = require("./Types")

local Catalog = {}

function Catalog.normalise(config: any): Types.CourseData
    local rawObby = if type(config) == "table" and type(config.Obby) == "table" then config.Obby else {}
    local defaults = Defaults.course()
    local platformsSrc = if type(rawObby.Platforms) == "table" then rawObby.Platforms else defaults.Platforms
    local killbricksSrc = if type(rawObby.Killbricks) == "table" then rawObby.Killbricks else defaults.Killbricks
    local jumpPadsSrc = if type(rawObby.JumpPads) == "table" then rawObby.JumpPads else defaults.JumpPads
    local checkpointsSrc = if type(rawObby.Checkpoints) == "table" then rawObby.Checkpoints else defaults.Checkpoints

    return {
        Platforms = Parts.platforms(platformsSrc),
        Killbricks = Parts.killbricks(killbricksSrc),
        JumpPads = Parts.jumpPads(jumpPadsSrc),
        Checkpoints = Checkpoints.normalise(checkpointsSrc),
    }
end

return Catalog
