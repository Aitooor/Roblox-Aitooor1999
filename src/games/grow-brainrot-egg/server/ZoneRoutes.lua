--!strict
local zones = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.RebirthZones)
local anchors = require(script.Parent.AnchorUtil)
local Routes = {}

function Routes.list(): { any }
    if not workspace:FindFirstChild("PhysicalMap") then
        local result = {}
        for i, zone in zones.list() do
            local angle = math.rad(zone.angleDeg)
            local direction = Vector3.new(math.cos(angle), 0, math.sin(angle))
            table.insert(result, {
                zone = zone,
                id = i + 1,
                cost = ({ 1500, 10000, 50000 })[i],
                target = direction * 112 + Vector3.new(6, 2.2, 6),
                generated = true,
            })
        end
        return result
    end
    local crystal = anchors.pos("CrystalCenter", Vector3.new(0, 2.2, -218))
    local boss = anchors.pos("BossCenter", Vector3.new(0, 2.4, -320))
    local galaxy = boss + Vector3.new(110, 0, 0)
    return {
        { zone = zones.byId("crystal_ridge"), id = 2, cost = 1500, target = crystal + Vector3.new(6, 0, 12) },
        { zone = zones.byId("neon_volcano"), id = 3, cost = 10000, target = boss + Vector3.new(6, 0, 12) },
        { zone = zones.byId("galaxy_sanctum"), id = 4, cost = 50000, target = galaxy },
    }
end

return Routes
