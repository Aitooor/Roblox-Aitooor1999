--!strict
-- Pure FloatingText spec: config normalisation, text formatting, style lookup, and payload clamping.

local Presets = require("./Presets")

export type Style = Presets.Style

export type Config = {
    MaxActive: number,
    Duration: number,
    RiseHeight: number,
    Styles: { [string]: Style },
}

export type Payload = {
    position: { number },
    kind: string,
    text: string,
}

local MAX_TEXT_LEN = 64
local DEFAULTS = { MaxActive = 24, Duration = 0.95, RiseHeight = 3.2 }

local Spec = {}

function Spec.normalise(config: any): Config
    local raw = if type(config) == "table" then config.FloatingText else nil
    if type(raw) ~= "table" then
        return {
            MaxActive = DEFAULTS.MaxActive,
            Duration = DEFAULTS.Duration,
            RiseHeight = DEFAULTS.RiseHeight,
            Styles = Presets.mergeStyles(nil),
        }
    end
    return {
        MaxActive = math.round(Presets.clampNum(raw.MaxActive, 1, 100, DEFAULTS.MaxActive)),
        Duration = Presets.clampNum(raw.Duration, 0.2, 5.0, DEFAULTS.Duration),
        RiseHeight = Presets.clampNum(raw.RiseHeight, 0.5, 20.0, DEFAULTS.RiseHeight),
        Styles = Presets.mergeStyles(raw.Styles),
    }
end

function Spec.styleOf(config: Config?, kind: any): Style
    local styles = if config and config.Styles then config.Styles else Presets.DEFAULTS
    local key = if type(kind) == "string" then kind else "normal"
    return styles[key] or styles.normal or Presets.DEFAULTS.normal
end

function Spec.format(kind: any, value: any, customText: string?): string
    if type(customText) == "string" and customText ~= "" then
        return string.sub(customText, 1, MAX_TEXT_LEN)
    end
    local key = if type(kind) == "string" then kind else "normal"
    local style = Presets.DEFAULTS[key] or Presets.DEFAULTS.normal
    local body = ""
    if type(value) == "number" then
        local safe = Presets.clampNum(value, -1e9, 1e9, 0)
        body = tostring(math.round(safe))
    elseif type(value) == "string" then
        body = value
    end
    return string.sub(style.Prefix .. body, 1, MAX_TEXT_LEN)
end

function Spec.buildPayload(position: any, kind: any, value: any, customText: string?): Payload
    local safeKind = if type(kind) == "string" and kind ~= "" then string.sub(kind, 1, 32) else "normal"
    return {
        position = Presets.normalisePos(position),
        kind = safeKind,
        text = Spec.format(safeKind, value, customText),
    }
end

return Spec
