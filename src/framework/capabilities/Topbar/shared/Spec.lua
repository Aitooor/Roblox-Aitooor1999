--!strict
-- Pure spec validator for declarative Topbar icons.

export type TopbarItem = {
    id: string,
    label: string,
    icon: string?,
    align: "Left" | "Center" | "Right",
    action: string,
}

local Spec = {}

function Spec.resolve(raw: any): { TopbarItem }
    local out: { TopbarItem } = {}
    if type(raw) ~= "table" then
        return out
    end
    for _, entry in raw do
        if type(entry) == "table" and type(entry.id) == "string" and entry.id ~= "" then
            local align = if entry.align == "Left" or entry.align == "Center" then entry.align else "Right"
            table.insert(out, {
                id = entry.id,
                label = if type(entry.label) == "string" then entry.label else entry.id,
                icon = if type(entry.icon) == "string" then entry.icon else nil,
                align = align :: any,
                action = if type(entry.action) == "string" then entry.action else entry.id,
            })
        end
    end
    return out
end

return Spec
