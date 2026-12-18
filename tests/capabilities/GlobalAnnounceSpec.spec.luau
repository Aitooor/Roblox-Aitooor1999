--!strict
-- Run headless: luau tests/capabilities/GlobalAnnounceSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Banner = require("../../src/framework/capabilities/GlobalAnnounce/shared/Banner")
local BannerTypes = require("../../src/framework/capabilities/GlobalAnnounce/shared/BannerTypes")

for _, name in BannerTypes.Order do
    local t = BannerTypes.Tiers[name]
    Assert.notNil(t, "tier exists: " .. name)
    Assert.equal(#t.Color, 3, "rgb color: " .. name)
end
Assert.isTrue(BannerTypes.Tiers.secret.Priority > BannerTypes.Tiers.mythic.Priority, "secret outranks mythic")

local cfg = Banner.normalise(nil)
Assert.equal(cfg.MaxQueue, 8, "default queue cap")
Assert.equal(Banner.normalise({ GlobalAnnounce = { MaxQueue = 999 } }).MaxQueue, 50, "queue cap clamped")

local item = Banner.build(cfg, "mythic", "MYTHIC DROP!", "found Sword", "Aitor")
Assert.equal(item.tier, "mythic", "tier kept")
Assert.equal(item.message, "Aitor found Sword", "actor prefixed")
Assert.equal(Banner.build(cfg, "bogus", "t", "m").tier, "info", "unknown tier falls back")

local queue: { Banner.Item } = {}
for i = 1, 5 do
    Banner.enqueue(queue, Banner.build(cfg, "info", "t" .. i, "m"), 3)
end
Assert.equal(#queue, 3, "queue capped")
Assert.equal(queue[1].title, "t3", "oldest dropped")
Assert.equal((Banner.dequeue(queue) :: Banner.Item).title, "t3", "FIFO dequeue")
Assert.equal(#queue, 2, "dequeue shrinks")
Assert.equal(Banner.dequeue({}), nil, "empty dequeue nil")

print("GlobalAnnounceSpec OK")
