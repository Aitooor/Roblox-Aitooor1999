// The art files: written for the manual drag, and untouched by a dry run.

import assert from "node:assert/strict";
import { existsSync, mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";

import { writeArt } from "../../scripts/lib/art-files.mjs";

const art = [{ name: "icon-512.png", size: "512x512", png: Buffer.from([1, 2, 3]) }];

test("a dry run writes nothing", () => {
    const dir = join(mkdtempSync(join(tmpdir(), "art-")), "storefront");
    const written = writeArt(dir, art, { dryRun: true });
    assert.equal(written[0].path.endsWith("icon-512.png"), true);
    assert.equal(existsSync(dir), false, "and does not even make the directory");
    rmSync(dir, { recursive: true, force: true });
});

test("a real run writes the bytes where it says", () => {
    const dir = mkdtempSync(join(tmpdir(), "art-"));
    const written = writeArt(dir, art);
    assert.equal(readFileSync(written[0].path).equals(art[0].png), true);
    rmSync(dir, { recursive: true, force: true });
});
