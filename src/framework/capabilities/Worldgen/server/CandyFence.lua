--!strict
-- Candy arena: white perimeter fence.

local Parts = require(script.Parent.Parts)
local newPart = Parts.newPart

local function buildFence(folder: Folder, r: number, topY: number, fenceWhite: Color3)
    local fenceEdge = r - 1.5
    local fenceSpan = fenceEdge * 2
    local rails = {
        { Vector3.new(fenceSpan, 0.5, 0.5), Vector3.new(0, topY + 1.8, -fenceEdge) },
        { Vector3.new(fenceSpan, 0.5, 0.5), Vector3.new(0, topY + 3.4, -fenceEdge) },
        { Vector3.new(fenceSpan, 0.5, 0.5), Vector3.new(0, topY + 1.8, fenceEdge) },
        { Vector3.new(fenceSpan, 0.5, 0.5), Vector3.new(0, topY + 3.4, fenceEdge) },
        { Vector3.new(0.5, 0.5, fenceSpan), Vector3.new(-fenceEdge, topY + 1.8, 0) },
        { Vector3.new(0.5, 0.5, fenceSpan), Vector3.new(-fenceEdge, topY + 3.4, 0) },
        { Vector3.new(0.5, 0.5, fenceSpan), Vector3.new(fenceEdge, topY + 1.8, 0) },
        { Vector3.new(0.5, 0.5, fenceSpan), Vector3.new(fenceEdge, topY + 3.4, 0) },
    }
    for i, rail in ipairs(rails) do
        newPart(folder, `FenceRail{i}`, rail[1], rail[2], fenceWhite, Enum.Material.SmoothPlastic)
    end

    local postCount = math.max(4, math.floor(fenceSpan / 10))
    for i = 0, postCount do
        local offset = -fenceEdge + (i / postCount) * fenceSpan
        newPart(
            folder,
            `FencePostN{i}`,
            Vector3.new(0.9, 4.4, 0.9),
            Vector3.new(offset, topY + 2.2, -fenceEdge),
            fenceWhite,
            Enum.Material.SmoothPlastic
        )
        newPart(
            folder,
            `FencePostS{i}`,
            Vector3.new(0.9, 4.4, 0.9),
            Vector3.new(offset, topY + 2.2, fenceEdge),
            fenceWhite,
            Enum.Material.SmoothPlastic
        )
        newPart(
            folder,
            `FencePostW{i}`,
            Vector3.new(0.9, 4.4, 0.9),
            Vector3.new(-fenceEdge, topY + 2.2, offset),
            fenceWhite,
            Enum.Material.SmoothPlastic
        )
        newPart(
            folder,
            `FencePostE{i}`,
            Vector3.new(0.9, 4.4, 0.9),
            Vector3.new(fenceEdge, topY + 2.2, offset),
            fenceWhite,
            Enum.Material.SmoothPlastic
        )
    end
end

return buildFence
