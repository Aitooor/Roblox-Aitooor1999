--!strict
-- Pure prefab spec validator for MapKit stalls and plaza layouts.

export type StallSpec = {
    id: string,
    title: string,
    x: number,
    z: number,
    yawDeg: number,
    accentHex: string,
    width: number,
    depth: number,
}

local PrefabSpec = {}

function PrefabSpec.normaliseStall(raw: any): StallSpec?
    if type(raw) ~= "table" or type(raw.id) ~= "string" or raw.id == "" then
        return nil
    end
    return {
        id = raw.id,
        title = if type(raw.title) == "string" then raw.title else raw.id,
        x = if type(raw.x) == "number" then raw.x else 0,
        z = if type(raw.z) == "number" then raw.z else 0,
        yawDeg = if type(raw.yawDeg) == "number" then raw.yawDeg else 0,
        accentHex = if type(raw.accentHex) == "string" then raw.accentHex else "#bc88ff",
        width = if type(raw.width) == "number" and raw.width > 4 then raw.width else 11,
        depth = if type(raw.depth) == "number" and raw.depth > 4 then raw.depth else 8,
    }
end

function PrefabSpec.normaliseList(rawList: any): { StallSpec }
    local out: { StallSpec } = {}
    if type(rawList) ~= "table" then
        return out
    end
    for _, raw in rawList do
        local spec = PrefabSpec.normaliseStall(raw)
        if spec then
            table.insert(out, spec)
        end
    end
    return out
end

return PrefabSpec
