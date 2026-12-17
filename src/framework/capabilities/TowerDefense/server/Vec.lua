--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Path = require(ReplicatedStorage.Framework.Capability.TowerDefense.Path)

local Vec = {}

function Vec.toVector3(p: Path.Point): Vector3
    return Vector3.new(p.x, p.y, p.z)
end

function Vec.fromVector3(v: Vector3): Path.Point
    return { x = v.X, y = v.Y, z = v.Z }
end

return Vec
