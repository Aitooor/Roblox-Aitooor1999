--!strict
-- Dungeon arena: fortress walls, battlements and corner towers.

local Parts = require(script.Parent.Parts)
local newPart = Parts.newPart

local function buildKeep(
    folder: Folder,
    r: number,
    topY: number,
    wallColor: Color3,
    trimColor: Color3,
    accentColor: Color3
)
    local wallHeight = 14
    local wallThick = 4
    local span = r * 2 + wallThick * 2
    local wallConfigs = {
        { Vector3.new(span, wallHeight, wallThick), Vector3.new(0, topY + wallHeight / 2, -r - wallThick / 2), true },
        { Vector3.new(span, wallHeight, wallThick), Vector3.new(0, topY + wallHeight / 2, r + wallThick / 2), true },
        { Vector3.new(wallThick, wallHeight, r * 2), Vector3.new(-r - wallThick / 2, topY + wallHeight / 2, 0), false },
        { Vector3.new(wallThick, wallHeight, r * 2), Vector3.new(r + wallThick / 2, topY + wallHeight / 2, 0), false },
    }
    for i, cfg in ipairs(wallConfigs) do
        local size = cfg[1] :: Vector3
        local pos = cfg[2] :: Vector3
        local alongX = cfg[3] :: boolean
        newPart(folder, `Wall{i}`, size, pos, wallColor, Enum.Material.Slate)

        local step = 8
        local halfSpan = (r - 6)
        local merlonCount = math.max(1, math.floor((halfSpan * 2) / step))
        for m = 0, merlonCount do
            local offset = -halfSpan + (m / math.max(1, merlonCount)) * (halfSpan * 2)
            local mx = if alongX then offset else pos.X
            local mz = if alongX then pos.Z else offset
            local mSize = if alongX
                then Vector3.new(3.6, 3.2, wallThick + 0.4)
                else Vector3.new(wallThick + 0.4, 3.2, 3.6)
            newPart(
                folder,
                `Merlon{i}_{m}`,
                mSize,
                Vector3.new(mx, topY + wallHeight + 1.6, mz),
                trimColor,
                Enum.Material.Slate
            )
        end
    end

    -- 4 corner towers with collars and glowing beacon caps.
    local cornerDist = r + wallThick / 2
    local corners = {
        { -cornerDist, -cornerDist },
        { cornerDist, -cornerDist },
        { -cornerDist, cornerDist },
        { cornerDist, cornerDist },
    }
    for i, c in ipairs(corners) do
        newPart(
            folder,
            `CornerTower{i}`,
            Vector3.new(9, 22, 9),
            Vector3.new(c[1], topY + 11, c[2]),
            wallColor,
            Enum.Material.Slate
        )
        newPart(
            folder,
            `CornerTowerCollar{i}`,
            Vector3.new(10.2, 1.8, 10.2),
            Vector3.new(c[1], topY + 19, c[2]),
            trimColor,
            Enum.Material.Slate
        )
        local beacon = newPart(
            folder,
            `CornerBeacon{i}`,
            Vector3.new(4, 2.2, 4),
            Vector3.new(c[1], topY + 23.1, c[2]),
            accentColor,
            Enum.Material.Neon
        )
        beacon.CanCollide = false
    end
end

return buildKeep
