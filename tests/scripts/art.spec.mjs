import assert from "node:assert/strict";
import { test } from "node:test";

import { icon, thumbnail } from "../../scripts/lib/art.mjs";

test("the icon is square, as Roblox requires", () => {
    const image = icon(512);
    assert.equal(image.width, 512);
    assert.equal(image.height, 512);
    assert.equal(image.rgba.length, 512 * 512 * 4);
});

test("a non-square thumbnail is allowed, an odd icon size is not", () => {
    const wide = thumbnail(1920, 1080);
    assert.equal(wide.width, 1920);
    assert.equal(wide.height, 1080);
    assert.equal(wide.rgba.length, 1920 * 1080 * 4);
    assert.throws(() => icon(511), /square/);
});

test("the art is opaque everywhere and not a flat colour", () => {
    const image = thumbnail(64, 64);
    const colours = new Set();
    for (let index = 0; index < image.rgba.length; index += 4) {
        assert.equal(image.rgba[index + 3], 255, "every pixel is opaque");
        colours.add(`${image.rgba[index]},${image.rgba[index + 1]},${image.rgba[index + 2]}`);
    }
    assert.ok(colours.size > 5, "the image has shading, not one flat colour");
});

test("the same size always draws the same image", () => {
    assert.deepEqual(thumbnail(32, 32).rgba, thumbnail(32, 32).rgba);
});

test("an impossible size is refused", () => {
    assert.throws(() => icon(0), /positive/);
    assert.throws(() => thumbnail(1920, 0), /positive/);
});
