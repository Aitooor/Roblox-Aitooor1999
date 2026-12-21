--!strict
-- Pure SemVer 2.0.0 formatting and validation helpers (no Roblox APIs).

export type Spec = {
    Major: number,
    Minor: number,
    Patch: number,
    Prerelease: string?,
}

local SemVer = {}

local function hasLeadingZero(segment: string): boolean
    return #segment > 1 and string.sub(segment, 1, 1) == "0"
end

function SemVer.base(spec: Spec): string
    return `{spec.Major}.{spec.Minor}.{spec.Patch}`
end

function SemVer.label(spec: Spec): string
    local pre = spec.Prerelease
    if type(pre) == "string" and pre ~= "" then
        return `{SemVer.base(spec)}-{pre}`
    end
    return SemVer.base(spec)
end

function SemVer.full(spec: Spec, placeVersion: number?): string
    if type(placeVersion) == "number" and placeVersion > 0 then
        return `{SemVer.label(spec)}+p{math.floor(placeVersion)}`
    end
    return SemVer.label(spec)
end

function SemVer.isValid(text: string): boolean
    if type(text) ~= "string" then
        return false
    end
    local major, minor, patch, rest = string.match(text, "^(%d+)%.(%d+)%.(%d+)(.*)$")
    if not major or not minor or not patch or not rest then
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
    return pre ~= nil or build ~= nil
end

return SemVer
