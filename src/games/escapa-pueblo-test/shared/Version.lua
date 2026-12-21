--!strict
-- Single source of truth for Escapa de este pueblo release versioning (SemVer 2.0.0).
-- Roblox PlaceVersion is build metadata only (`+p<N>`), never the release version.

export type VersionInfo = {
    Major: number,
    Minor: number,
    Patch: number,
    Prerelease: string?,
    base: () -> string,
    label: () -> string,
    full: (placeVersion: number?) -> string,
    isValid: (text: string) -> boolean,
}

local Version: VersionInfo = {
    Major = 0,
    Minor = 10,
    Patch = 0,
    Prerelease = "dev",
} :: any

local function hasLeadingZero(segment: string): boolean
    return #segment > 1 and string.sub(segment, 1, 1) == "0"
end

function Version.base(): string
    return `{Version.Major}.{Version.Minor}.{Version.Patch}`
end

function Version.label(): string
    local pre = Version.Prerelease
    if type(pre) == "string" and pre ~= "" then
        return `{Version.base()}-{pre}`
    end
    return Version.base()
end

function Version.full(placeVersion: number?): string
    if type(placeVersion) == "number" and placeVersion > 0 then
        return `{Version.label()}+p{math.floor(placeVersion)}`
    end
    return Version.label()
end

function Version.isValid(text: string): boolean
    if type(text) ~= "string" then
        return false
    end
    local major, minor, patch, rest = string.match(text, "^(%d+)%.(%d+)%.(%d+)(.*)$")
    if not major or not minor or not patch then
        return false
    end
    if hasLeadingZero(major) or hasLeadingZero(minor) or hasLeadingZero(patch) then
        return false
    end
    if rest == "" then
        return true
    end
    local pre, build = string.match(rest, "^%-([0-9A-Za-z%.%-]+)%+([0-9A-Za-z%.%-]+)$")
    if not pre then
        pre = string.match(rest, "^%-([0-9A-Za-z%.%-]+)$")
    end
    if not pre and not build then
        build = string.match(rest, "^%+([0-9A-Za-z%.%-]+)$")
    end
    if not pre and not build then
        return false
    end
    return true
end

return Version
