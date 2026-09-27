--!strict
-- Run headless: luau tests/capabilities/WorldgenChunks.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Chunks = require("../../src/framework/capabilities/Worldgen/shared/Chunks")

Assert.equal(Chunks.of(0, 0, 256).X, 0, "the origin is chunk 0")
Assert.equal(Chunks.of(255, 255, 256).X, 0, "the last stud of chunk 0 stays in chunk 0")
Assert.equal(Chunks.of(256, 256, 256).X, 1, "the first stud of chunk 1 is chunk 1")
Assert.equal(Chunks.of(-1, -1, 256).X, -1, "a negative position is the chunk before the origin")
Assert.equal(Chunks.of(-257, 0, 256).X, -2, "far negative positions keep counting down")

local view = Chunks.around(0, 0, 2)
Assert.equal(#view, 25, "a view distance of 2 is a 5x5 square")
local seen: { [string]: boolean } = {}
local hasCentre = false
for _, coord in ipairs(view) do
    local key = Chunks.key(coord.X, coord.Z)
    Assert.isTrue(seen[key] == nil, `{key} appears once`)
    seen[key] = true
    if coord.X == 0 and coord.Z == 0 then
        hasCentre = true
    end
end
Assert.isTrue(hasCentre, "the square contains the centre chunk")
Assert.isTrue(seen[Chunks.key(-2, 2)] == true, "the square reaches the far corner")
Assert.isTrue(seen[Chunks.key(3, 0)] == nil, "the square does not overshoot")

-- The centre chunk comes first, so the spawn chunk is built before the rest.
local ordered = Chunks.around(4, -3, 2)
Assert.equal(ordered[1].X, 4, "the centre chunk comes first")
Assert.equal(ordered[1].Z, -3, "the centre chunk comes first (z)")

local far = Chunks.of(1000000, -1000000, 256)
Assert.isTrue(far.X > 0 and far.Z < 0, "far coordinates keep their sign")

print("Worldgen/Chunks tests passed")

-- A sweep must never unload the world it built for a player who has not joined yet.
Assert.equal(#Chunks.toUnload({ "0:0", "1:0" }, {}, false), 0, "with nobody in the server, nothing is unloaded")
Assert.equal(#Chunks.toUnload({ "0:0", "1:0" }, { ["0:0"] = true }, false), 0, "not even what nobody is near")
local doomed = Chunks.toUnload({ "0:0", "1:0" }, { ["0:0"] = true }, true)
Assert.equal(#doomed, 1, "with players, the chunks nobody is near do go")
Assert.equal(doomed[1], "1:0", "and it is the unwanted one")
print("Chunks unload rule: ok")
