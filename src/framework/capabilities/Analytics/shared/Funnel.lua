--!strict
-- Pure funnel definition: the ordered steps a player is expected to walk, so the
-- numbers read back later are the ones we meant to measure.

local Funnel = {}

local DEFAULTS: { string } = { "join", "first_collectable", "shop", "purchase" }

function Funnel.normalise(config: any): { string }
    local configured = if type(config) == "table" then config.Analytics else nil
    if configured ~= nil and type(configured) ~= "table" then
        error("config.Analytics must be a table", 2)
    end
    configured = configured or {}

    local steps = configured.Funnel
    if steps == nil then
        return table.clone(DEFAULTS)
    end
    if type(steps) ~= "table" then
        error("Analytics.Funnel must be a list of steps", 2)
    end

    local stepList = steps :: { any }
    local seen: { [string]: boolean } = {}
    local result: { string } = {}
    for index, step in ipairs(stepList) do
        if type(step) ~= "string" or step == "" then
            error(`step #{index} must be a non-empty name`, 2)
        end
        if seen[step] then
            error(`the funnel lists {step} twice`, 2)
        end
        seen[step] = true
        table.insert(result, step)
    end
    if #result == 0 then
        error("a funnel needs at least one step", 2)
    end
    return result
end

function Funnel.index(steps: { string }, name: string): number?
    for index, step in ipairs(steps) do
        if step == name then
            return index
        end
    end
    return nil
end

export type Resolved = {
    Name: string,
    Funnel: { string },
    Steps: { Join: string, FirstCollectable: string, Shop: string },
}

-- The step names each signal maps to. A name that is not in the funnel would report a
-- step nobody measures, so it is refused here rather than silently dropped later.
function Funnel.resolve(config: any): Resolved
    local funnel = Funnel.normalise(config)
    local configured: any = {}
    if type(config) == "table" and type(config.Analytics) == "table" then
        configured = config.Analytics
    end
    local name = if type(configured.Name) == "string" and configured.Name ~= "" then configured.Name else "Main"
    local given: any = {}
    if type(configured.Steps) == "table" then
        given = configured.Steps
    end

    local function step(key: string, fallback: string): string
        local value = given[key]
        if value == nil then
            value = fallback
        end
        if type(value) ~= "string" or Funnel.index(funnel, value) == nil then
            error(`Analytics.Steps.{key} must name a step of the funnel`, 2)
        end
        return value
    end

    return {
        Name = name,
        Funnel = funnel,
        Steps = {
            Join = step("Join", funnel[1]),
            FirstCollectable = step("FirstCollectable", "first_collectable"),
            Shop = step("Shop", "shop"),
        },
    }
end

return Funnel
