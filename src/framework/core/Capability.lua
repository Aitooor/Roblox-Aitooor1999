--!strict
-- Pure capability registry maths: contract types, validation and dependency
-- ordering. The realm runners bind Roblox and call Init/Start using this order.

local Capability = {}

export type Definition = {
    Id: string,
    Depends: { string }?,
    Priority: number?,
}

-- Returns an error message when the composition is invalid, or nil when valid.
function Capability.validate(definitions: { Definition }): string?
    local byId: { [string]: Definition } = {}
    for _, definition in ipairs(definitions) do
        if byId[definition.Id] then
            return `duplicate capability id: {definition.Id}`
        end
        byId[definition.Id] = definition
    end
    for _, definition in ipairs(definitions) do
        for _, dependency in ipairs(definition.Depends or {}) do
            if not byId[dependency] then
                return `capability {definition.Id} depends on {dependency}, which is not composed`
            end
        end
    end
    return nil
end

-- Orders capabilities so every dependency boots before its dependent.
-- Ties fall back to Priority, then to id order. Throws on a cycle.
function Capability.order(definitions: { Definition }): { Definition }
    local problem = Capability.validate(definitions)
    if problem then
        error(problem, 2)
    end

    local byId: { [string]: Definition } = {}
    for _, definition in ipairs(definitions) do
        byId[definition.Id] = definition
    end

    local sorted: { Definition } = {}
    local state: { [string]: string } = {}

    local function visit(definition: Definition, stack: { string })
        local current = state[definition.Id]
        if current == "done" then
            return
        end
        if current == "visiting" then
            table.insert(stack, definition.Id)
            error(`dependency cycle: {table.concat(stack, " -> ")}`, 2)
        end

        state[definition.Id] = "visiting"
        table.insert(stack, definition.Id)

        local dependencies = table.clone(definition.Depends or {})
        table.sort(dependencies)
        for _, dependency in ipairs(dependencies) do
            visit(byId[dependency], stack)
        end

        table.remove(stack)
        state[definition.Id] = "done"
        table.insert(sorted, definition)
    end

    local seeded = table.clone(definitions)
    table.sort(seeded, function(a, b)
        local priorityA = a.Priority or 0
        local priorityB = b.Priority or 0
        if priorityA ~= priorityB then
            return priorityA < priorityB
        end
        return a.Id < b.Id
    end)

    for _, definition in ipairs(seeded) do
        visit(definition, {})
    end

    return sorted
end

return Capability
