--!strict
-- Pure HUD notification badge evaluator for quick-action sidebar tabs.

local Tools = require("./Tools")

local BadgeRules = {}

function BadgeRules.compute(state: any): { [string]: boolean }
    local flags: { [string]: boolean } = {}
    if type(state) ~= "table" then
        return flags
    end
    local coins = tonumber(state.coins) or 0
    if type(state.eggs) == "table" then
        for _, qty in pairs(state.eggs) do
            if type(qty) == "number" and qty > 0 then
                flags.eggs = true
                break
            end
        end
    end
    if (tonumber(state.freeSpins) or 0) > 0 then
        flags.rewards = true
    end
    local rebirthCost = tonumber(state.rebirthCost) or 5000
    if coins >= rebirthCost then
        flags.rebirth = true
    end
    local owned = if type(state.ownedTools) == "table" then state.ownedTools else {}
    for _, tool in ipairs(Tools.list()) do
        if not owned[tool.id] and tool.cost > 0 and coins >= tool.cost then
            flags.tools = true
            break
        end
    end
    return flags
end

return BadgeRules
