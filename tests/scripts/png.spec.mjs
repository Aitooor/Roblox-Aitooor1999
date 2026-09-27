import assert from "node:assert/strict";
import { test } from "node:test";

import { crc32, encodePng } from "../../scripts/lib/png.mjs";

test("a PNG starts with its signature and has an IHDR with the right size", () => {
    const png = encodePng(2, 3, new Uint8Array(2 * 3 * 4));
    assert.deepEqual([...png.subarray(0, 8)], [137, 80, 78, 71, 13, 10, 26, 10]);
    assert.equal(png.readUInt32BE(16), 2);
    assert.equal(png.readUInt32BE(20), 3);
});

test("a PNG ends with an empty IEND chunk", () => {
    const png = encodePng(1, 1, new Uint8Array(4));
    assert.equal(png.readUInt32BE(png.length - 12), 0, "the IEND length is zero");
    assert.equal(png.subarray(png.length - 8, png.length - 4).toString("ascii"), "IEND");
});

test("every chunk's CRC matches its own bytes", () => {
    const png = encodePng(4, 4, new Uint8Array(4 * 4 * 4).fill(255));
    let offset = 8;
    while (offset < png.length) {
        const length = png.readUInt32BE(offset);
        const type = png.subarray(offset + 4, offset + 8);
        const body = png.subarray(offset + 8, offset + 8 + length);
        const expected = png.readUInt32BE(offset + 8 + length);
        assert.equal(crc32(Buffer.concat([type, body])), expected, `chunk ${type.toString("ascii")}`);
        offset += 12 + length;
    }
});

test("the CRC of a known string is the documented value", () => {
    assert.equal(crc32(Buffer.from("123456789", "ascii")), 0xcbf43926);
});

test("a wrong pixel buffer is refused instead of writing a corrupt image", () => {
    assert.throws(() => encodePng(2, 2, new Uint8Array(3)), /2 \* 2 \* 4/);
    assert.throws(() => encodePng(0, 2, new Uint8Array(0)), /positive/);
    assert.throws(() => encodePng(1.5, 2, new Uint8Array(12)), /positive/);
});

test("the file has content beyond the header", () => {
    const png = encodePng(8, 8, new Uint8Array(8 * 8 * 4).fill(200));
    assert.ok(png.length > 8 + 25, "the file has content beyond the header");
});
