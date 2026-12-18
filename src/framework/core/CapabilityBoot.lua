--!strict
-- Dependency-ordered capability lifecycle: Init, Start, and reverse-order Destroy.

local Order = require("./CapabilityOrder")
local Types = require("./CapabilityTypes")

local CapabilityBoot = {}

local function report(context: any, message: string)
    local logger = context.Logger :: Types.Reporter?
    if logger then
        logger:error(message)
    end
end

local function indexAndOrder(parts: { Types.Part }): ({ [string]: Types.Part }, { Types.Composition })
    local byId: { [string]: Types.Part } = {}
    local compositions: { Types.Composition } = {}
    for _, part in ipairs(parts) do
        byId[part.Id] = part
        compositions[#compositions + 1] = { Id = part.Id, Depends = part.Depends, Priority = part.Priority }
    end
    return byId, Order.order(compositions)
end

local function missingDependency(composition: Types.Composition, initialised: { [string]: boolean }): string?
    for _, dependency in ipairs(composition.Depends or {}) do
        if not initialised[dependency] then
            return dependency
        end
    end
    return nil
end

-- Boots capabilities in dependency order: Init all, then Start initialised ones.
-- Failures are reported via context.Logger and skipped without halting boot.
function CapabilityBoot.boot(parts: { Types.Part }, context: any): { [string]: any }
    context.apis = if type(context.apis) == "table" then context.apis else {}
    local apis: { [string]: any } = context.apis
    if type(context.get) ~= "function" then
        context.get = function(id: string): any
            return apis[id]
        end
    end

    local byId, ordered = indexAndOrder(parts)
    local initialised: { [string]: boolean } = {}

    for _, composition in ipairs(ordered) do
        local part = byId[composition.Id]
        if part then
            local missing = missingDependency(composition, initialised)
            if missing then
                report(context, `capability {composition.Id} skipped: {missing} did not initialise`)
            elseif not part.Init then
                initialised[part.Id] = true
            else
                local ok, result = pcall(part.Init, context)
                if ok then
                    apis[part.Id] = result or true
                    initialised[part.Id] = true
                else
                    report(context, `capability {part.Id} failed to Init: {result}`)
                end
            end
        end
    end

    for _, composition in ipairs(ordered) do
        local part = byId[composition.Id]
        if part and initialised[part.Id] and part.Start then
            local ok, err = pcall(part.Start, context, apis[part.Id])
            if not ok then
                report(context, `capability {part.Id} failed to Start: {err}`)
            end
        end
    end

    return apis
end

-- Tears capabilities down in reverse boot order; failures are reported and skipped.
function CapabilityBoot.destroy(parts: { Types.Part }, context: any, apis: { [string]: any })
    local byId, ordered = indexAndOrder(parts)
    for index = #ordered, 1, -1 do
        local id = ordered[index].Id
        local part = byId[id]
        if part and part.Destroy then
            local ok, err = pcall(part.Destroy, context, apis[id])
            if not ok then
                report(context, `capability {id} failed to Destroy: {err}`)
            end
        end
    end
end

return CapabilityBoot
