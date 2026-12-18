--!strict
-- Run headless: luau tests/capabilities/GiftShopSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Gifts = require("../../src/framework/capabilities/GiftShop/shared/Gifts")

local defaults = Gifts.normalise(nil)
Assert.equal(#defaults, 3, "default catalog has three gifts")
Assert.equal(defaults[1].ProductId, 0, "default ProductId is dev-safe zero")

local item = Gifts.find(defaults, "gift_medium")
Assert.notNil(item, "find locates a gift by id")
Assert.equal(Gifts.find(defaults, "nope"), nil, "find returns nil for unknown id")

local selfOk, selfReason = Gifts.canGift(item, 1, 1)
Assert.equal(selfOk, false, "self-gifting is blocked")
Assert.notNil(selfReason, "self-gift explains why")
Assert.equal((Gifts.canGift(item, 1, 2)), true, "gifting another player is allowed")
Assert.equal((Gifts.canGift(item, 1, 0)), false, "missing recipient is rejected")
Assert.equal((Gifts.canGift(nil, 1, 2)), false, "unknown gift is rejected")

local custom =
    Gifts.normalise({ GiftShop = { Gifts = { { Id = "a", Robux = 10, RewardCoins = 5 }, { Id = "a" }, { Id = "" } } } })
Assert.equal(#custom, 1, "duplicate and empty ids are dropped")
Assert.equal(custom[1].Title, "a", "title falls back to id")

local snap = Gifts.snapshot(defaults, { [1] = "Me", [2] = "Bob", [3] = "Amy" }, 1, 2)
Assert.equal(#snap.Items, 3, "snapshot lists every gift")
Assert.equal(snap.Items[1].CanGift, true, "valid target can be gifted")
Assert.equal(#snap.Recipients, 2, "sender is excluded from recipients")
Assert.equal(snap.Recipients[1].Name, "Bob", "recipients sorted by user id")
Assert.equal(Gifts.snapshot(defaults, {}, 1, 1).Items[1].CanGift, false, "self target blocks snapshot rows")
print("GiftShopSpec: ok")
