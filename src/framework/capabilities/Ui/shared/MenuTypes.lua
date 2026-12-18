--!strict
-- Shared types, constants, and primitive validators for Menu specs.

local MenuTypes = {}

export type Action = "buy" | "claim" | "none"

export type Row = {
    Id: string,
    Label: string,
    Value: string,
    Action: Action,
    Enabled: boolean,
}

export type Tab = {
    Id: string,
    Label: string,
    Rows: { Row },
}

export type Spec = {
    Title: string,
    Tabs: { Tab },
}

MenuTypes.ACTIONS = {
    buy = true,
    claim = true,
    none = true,
} :: { [string]: boolean }

-- The label on a row's button, which is the only thing the renderer knows about an action.
MenuTypes.BUTTONS = {
    buy = "BUY",
    claim = "CLAIM",
    none = "",
}

function MenuTypes.text(value: any, label: string, fallback: string?): string
    if value == nil then
        return fallback or ""
    end
    if type(value) ~= "string" then
        error(`{label} must be a string`, 3)
    end
    return value
end

function MenuTypes.identifier(value: any, label: string): string
    if type(value) ~= "string" or value == "" then
        error(`{label} must be a non-empty id`, 3)
    end
    return value
end

return MenuTypes
