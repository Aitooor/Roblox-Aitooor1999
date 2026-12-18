--!strict
-- Default 30-second onboarding steps when Config.Tutorial is omitted.

local Types = require("./Types")

type Step = Types.Step

local Defaults = {}

local DEFAULTS: { Step } = {
    {
        Id = "move",
        Title = "Move & Explore",
        Description = "Use WASD or thumbstick to move around.",
    },
    {
        Id = "interact",
        Title = "Collect or Battle",
        Description = "Pick up glowing items or engage nearby foes.",
    },
    {
        Id = "menu",
        Title = "Open Upgrades",
        Description = "Tap MENU or talk to an NPC to power up.",
    },
}

local function cloneStep(step: Step): Step
    return {
        Id = step.Id,
        Title = step.Title,
        Description = step.Description,
    }
end

function Defaults.clone(): { Step }
    local out: { Step } = {}
    for _, step in ipairs(DEFAULTS) do
        table.insert(out, cloneStep(step))
    end
    return out
end

return Defaults
