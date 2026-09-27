// The place-to-universe lookup: what it returns, and what it refuses to believe.

import assert from "node:assert/strict";
import { test } from "node:test";

import { universeIdForPlace, universeIdFromPayload } from "../../scripts/lib/ids.mjs";

const okResponse = (body) => ({ ok: true, json: async () => body });

test("a place id resolves to its universe", async () => {
    let asked;
    const id = await universeIdForPlace(920587237, async (url) => {
        asked = url;
        return okResponse({ universeId: 383310974 });
    });
    assert.equal(id, 383310974);
    assert.equal(asked, "https://apis.roblox.com/universes/v1/places/920587237/universe");
});

test("an answer without a universe id is refused", () => {
    assert.throws(() => universeIdFromPayload({}), /no universe id/);
    assert.throws(() => universeIdFromPayload({ universeId: 0 }), /no universe id/);
    assert.throws(() => universeIdFromPayload({ universeId: "383310974" }), /no universe id/);
    assert.throws(() => universeIdFromPayload(undefined), /no universe id/);
});

test("an unknown place says so with its status", async () => {
    await assert.rejects(
        () => universeIdForPlace(1, async () => ({ ok: false, status: 404 })),
        /HTTP 404/
    );
});
