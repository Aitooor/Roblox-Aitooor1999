import assert from "node:assert/strict";
import { test } from "node:test";

import { buildRequests, describeRequests, parseConfig, resolveKey } from "../../scripts/lib/storefront.mjs";

const ENV = { ROBLOX_API_KEY: "super-secret-key", ROBLOX_UNIVERSE_ID: "123", ROBLOX_PLACE_ID: "456" };
const NO_IDS = { ROBLOX_API_KEY: "super-secret-key" };
const NO_KEY = { ROBLOX_UNIVERSE_ID: "1", ROBLOX_PLACE_ID: "2" };

test("the ids and the copy come from the game, the key only from the environment", () => {
    const config = parseConfig({ universeId: 123, placeId: 456, name: "Orb Rush", description: "Collect orbs." }, ENV);
    assert.equal(config.universeId, 123);
    assert.equal(config.name, "Orb Rush");
    assert.equal(config.apiKey, "super-secret-key");
    assert.equal(config.keySource, "the environment");
});

test("a missing id is named instead of publishing to the wrong place", () => {
    assert.throws(() => parseConfig({ placeId: 456, name: "a", description: "b" }, NO_IDS), /universeId/);
    assert.throws(() => parseConfig({ universeId: 1, name: "a", description: "b" }, NO_IDS), /placeId/);
    assert.throws(() => parseConfig({ universeId: 1, placeId: 2, description: "b" }, NO_IDS), /name/);
});

test("a description longer than Roblox allows is refused before anything is uploaded", () => {
    const long = "x".repeat(1001);
    assert.throws(() => parseConfig({ universeId: 1, placeId: 2, name: "a", description: long }, ENV), /1000/);
});

test("the key can come from the keychain, and is required otherwise", () => {
    const project = { universeId: 1, placeId: 2, name: "a", description: "b" };
    assert.throws(() => parseConfig(project, NO_KEY), /ROBLOX_API_KEY|keychain/);

    const fromKeychain = parseConfig(project, NO_KEY, {
        readKeychain: (service) => (service === "roblox-open-cloud" ? "stored-key" : undefined),
    });
    assert.equal(fromKeychain.apiKey, "stored-key");
    assert.equal(fromKeychain.keySource, "the keychain");
});

test("the environment wins over the keychain", () => {
    const resolved = resolveKey(ENV, () => "stored-key");
    assert.equal(resolved.key, "super-secret-key");
    assert.equal(resolved.source, "the environment");
});

test("with no key anywhere the error names both ways to provide one", () => {
    assert.throws(() => resolveKey({}, () => undefined), /ROBLOX_API_KEY.*keychain/);
});

test("a dry run needs no key and no ids", () => {
    const dry = parseConfig({ name: "Orb Rush", description: "Collect orbs." }, {}, { dryRun: true });
    assert.equal(dry.apiKey, undefined);
    assert.equal(dry.universeId, 0);
});

test("the request list covers the copy, the icon and every thumbnail", () => {
    const config = parseConfig({ universeId: 123, placeId: 456, name: "Orb Rush", description: "Collect orbs." }, ENV);
    const requests = buildRequests(config, {
        icon: Buffer.from([1, 2, 3]),
        thumbnails: [Buffer.from([4]), Buffer.from([5])],
    });
    assert.equal(requests.length, 4, "one patch, one icon and two thumbnails");
    assert.equal(requests[0].method, "PATCH");
    assert.match(requests[0].url, /universes\/123$/);
    assert.match(requests[1].url, /game-icon\/games\/123\/language-codes\/en-us$/);
    assert.match(requests[3].url, /game-thumbnails\/games\/123\/language-codes\/en-us\/image$/);
    assert.ok(requests.every((request) => request.headers["x-api-key"] === "super-secret-key"));
});

test("a placeholder id of zero is 'not set yet', not an id", () => {
    const template = { universeId: 0, placeId: 0, name: "Orb Rush", description: "Collect orbs." };
    assert.throws(() => parseConfig(template, ENV), /universeId/);
    const dry = parseConfig(template, {}, { dryRun: true });
    assert.equal(dry.universeId, 0, "the guide's template still dry-runs");
});

test("the dry-run description never leaks the key", () => {
    const config = parseConfig({ universeId: 123, placeId: 456, name: "Orb Rush", description: "Collect orbs." }, ENV);
    const requests = buildRequests(config, { icon: Buffer.from([1]), thumbnails: [] });
    const lines = describeRequests(requests);
    assert.equal(lines.length, requests.length);
    assert.ok(
        lines.every((line) => !line.includes("super-secret-key")),
        "no line contains the key"
    );
});
