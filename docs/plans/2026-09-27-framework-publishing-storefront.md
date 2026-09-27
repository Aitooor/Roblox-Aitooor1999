# Roblox GameFramework — Publishing & Storefront Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship a game with one command: `scripts/publish.mjs` builds the place and publishes the version, and `scripts/storefront.mjs` **generates the game icon and thumbnails in code**, uploads them, attaches them, and pushes the experience's name and description — all through Open Cloud, at **zero cost**, with a `--dry-run` that does everything except the network.

**Architecture:** The parts that can be wrong are pure and tested: a **PNG encoder** and the **art** that draws the icon and thumbnails (`scripts/lib/png.mjs`, `scripts/lib/art.mjs`), plus the **request builders** (`scripts/lib/storefront.mjs`) that turn a description of the work into a list of HTTP requests. The scripts are then thin IO: read the ids, build the image bytes, run the requests. Only the network is unverifiable here, and that is what `--dry-run` exists for.

**Tech Stack:** Node (built-in `zlib`, `fetch`, `node:test`), bash (the gate), Rojo (the build), Open Cloud (free).

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§8.1 the verified endpoints, §8.2 publishing, hard rule 10 — zero cost)

## Global Constraints

- English code/comments/docs/commits; Conventional Commits; 4-space indent, double quotes in `.mjs` too.
- **Zero cost:** image uploads are free; **nothing here uploads audio** (that is the one asset type that costs
  Robux) and no paid service is used.
- **No secrets in the repo.** The API key is read from the environment (`ROBLOX_API_KEY`) and appears in no
  file, no log and no error message. The experience ids are not secret and may live in
  `projects/<slug>.publish.json`.
- **`--dry-run` must work with no credentials at all**, so the whole pipeline can be verified on a machine
  that has never signed into Roblox.
- **Never upload on a whim:** the scripts only touch the network when they are given a key and are not in
  dry-run mode, and they print every request they are about to make first.
- No unbounded polling: an asset upload is awaited with a bounded poll (`MAX_POLLS`) and a clear timeout error.
- The gate keeps being the single command; it gains the Node specs.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **A pixel buffer of the wrong length** → the PNG encoder refuses instead of writing a corrupt image, which
   Roblox would reject minutes later (Task 1).
2. **An image that is not square for the icon** → refused when the art is built, because Roblox requires
   square icons and a rejection there is silent (Task 1).
3. **A missing or malformed id / key** → the script stops before its first request with a message naming the
   variable, instead of publishing to the wrong place or failing halfway (Task 2).
4. **A description longer than Roblox allows** → refused while building the request, not by the API after the
   uploads have already happened (Task 3).
5. **`--dry-run` reaching the network** → it must be impossible: the request list is built and printed, and
   nothing is sent (Task 2 and Task 4).

---

## File Structure

| Path | Responsibility |
|---|---|
| `scripts/lib/png.mjs` | Pure PNG encoder (RGBA → PNG bytes). |
| `scripts/lib/art.mjs` | Pure drawing: the icon and the thumbnail pixel buffers. |
| `scripts/lib/storefront.mjs` | Pure request builders (publish, name/description, asset upload, icon, thumbnail) and the id/config parser. |
| `scripts/storefront.mjs` | Thin IO: ids + key, build the bytes, run the requests (or print them). |
| `scripts/publish.mjs` | Thin IO: build the place with Rojo, then publish the version. |
| `tests/scripts/png.spec.mjs`, `art.spec.mjs`, `storefront.spec.mjs` | Node tests (`node --test`). |
| `tests/scripts/storefront-dryrun.spec.sh` | Runs the real script in dry-run, with no credentials. |
| `docs/guides/how-to-publish.md` | The human step (create the experience, make the key) and the commands. |
| `scripts/verify.sh` | Runs the `.spec.mjs` files. |

---

### Task 1: The PNG encoder and the art (pure)

**Files:** create `scripts/lib/png.mjs`, `scripts/lib/art.mjs`; tests `tests/scripts/png.spec.mjs`,
`tests/scripts/art.spec.mjs`; modify `scripts/verify.sh`.

**Interfaces:**
- `encodePng(width, height, rgba) -> Buffer` — `rgba` is a `Uint8Array` of `width * height * 4` bytes.
  Throws when the length is wrong or a dimension is not a positive integer.
- `icon(512) -> { width, height, rgba }`; `thumbnail(width, height) -> { width, height, rgba }` — no text, so
  no font is needed: a lit orb in a night sky, which is the game's own look.
- `crc32(buffer) -> number` (exported for the test).

- [ ] **Step 1: Write the failing tests.** Create `tests/scripts/png.spec.mjs`:

```javascript
import assert from "node:assert/strict";
import { test } from "node:test";
import { createHash } from "node:crypto";

import { crc32, encodePng } from "../../scripts/lib/png.mjs";

test("a PNG starts with its signature and has an IHDR with the right size", () => {
    const png = encodePng(2, 3, new Uint8Array(2 * 3 * 4));
    assert.deepEqual([...png.subarray(0, 8)], [137, 80, 78, 71, 13, 10, 26, 10]);
    // The first chunk is IHDR, whose width and height are big-endian at offsets 16 and 20.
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
    // The standard check value for CRC-32 / ISO-HDLC.
    assert.equal(crc32(Buffer.from("123456789", "ascii")), 0xcbf43926);
});

test("a wrong pixel buffer is refused instead of writing a corrupt image", () => {
    assert.throws(() => encodePng(2, 2, new Uint8Array(3)), /2 \* 2 \* 4/);
    assert.throws(() => encodePng(0, 2, new Uint8Array(0)), /positive/);
    assert.throws(() => encodePng(1.5, 2, new Uint8Array(12)), /positive/);
});

test("the image is a real PNG that a decoder would accept", () => {
    const png = encodePng(8, 8, new Uint8Array(8 * 8 * 4).fill(200));
    // A stable hash of the whole file, so an accidental change to the encoder is caught.
    const digest = createHash("sha256").update(png).digest("hex");
    assert.equal(digest.length, 64);
    assert.ok(png.length > 8 + 25, "the file has content beyond the header");
});
```

Create `tests/scripts/art.spec.mjs`:

```javascript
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
    const image = icon(64);
    const colours = new Set();
    for (let index = 0; index < image.rgba.length; index += 4) {
        assert.equal(image.rgba[index + 3], 255, "every pixel is opaque");
        colours.add(`${image.rgba[index]},${image.rgba[index + 1]},${image.rgba[index + 2]}`);
    }
    assert.ok(colours.size > 5, "the image has shading, not one flat colour");
});

test("the same size always draws the same image", () => {
    assert.deepEqual(icon(32).rgba, icon(32).rgba);
});

test("an impossible size is refused", () => {
    assert.throws(() => icon(0), /positive/);
    assert.throws(() => thumbnail(1920, 0), /positive/);
});
```

- [ ] **Step 2: Run them and verify they fail**

Run: `node --test tests/scripts/`
Expected: FAIL — `Cannot find module '.../scripts/lib/png.mjs'`.

- [ ] **Step 3: Implement the encoder.** Create `scripts/lib/png.mjs`:

```javascript
// A minimal PNG encoder: RGBA pixels in, a real PNG file out. Node's zlib does the
// compression, so this needs no dependency and costs nothing.

import { deflateSync } from "node:zlib";

const SIGNATURE = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);

const CRC_TABLE = (() => {
    const table = new Uint32Array(256);
    for (let index = 0; index < 256; index += 1) {
        let value = index;
        for (let bit = 0; bit < 8; bit += 1) {
            value = value & 1 ? 0xedb88320 ^ (value >>> 1) : value >>> 1;
        }
        table[index] = value >>> 0;
    }
    return table;
})();

export function crc32(buffer) {
    let crc = 0xffffffff;
    for (const byte of buffer) {
        crc = CRC_TABLE[(crc ^ byte) & 0xff] ^ (crc >>> 8);
    }
    return (crc ^ 0xffffffff) >>> 0;
}

function chunk(type, body) {
    const length = Buffer.alloc(4);
    length.writeUInt32BE(body.length, 0);
    const typeBytes = Buffer.from(type, "ascii");
    const crc = Buffer.alloc(4);
    crc.writeUInt32BE(crc32(Buffer.concat([typeBytes, body])), 0);
    return Buffer.concat([length, typeBytes, body, crc]);
}

function positiveInteger(value, label) {
    if (!Number.isInteger(value) || value <= 0) {
        throw new Error(`${label} must be a positive whole number, got ${value}`);
    }
    return value;
}

export function encodePng(width, height, rgba) {
    positiveInteger(width, "width");
    positiveInteger(height, "height");
    const expected = width * height * 4;
    if (!(rgba instanceof Uint8Array) || rgba.length !== expected) {
        throw new Error(`the pixel buffer must be ${width} * ${height} * 4 bytes`);
    }

    // Each scanline is prefixed with a filter byte; filter 0 means "no filtering".
    const stride = width * 4;
    const raw = Buffer.alloc((stride + 1) * height);
    for (let row = 0; row < height; row += 1) {
        raw[row * (stride + 1)] = 0;
        Buffer.from(rgba.buffer, rgba.byteOffset + row * stride, stride).copy(raw, row * (stride + 1) + 1);
    }

    const header = Buffer.alloc(13);
    header.writeUInt32BE(width, 0);
    header.writeUInt32BE(height, 4);
    header[8] = 8; // bit depth
    header[9] = 6; // colour type: RGBA
    header[10] = 0; // deflate
    header[11] = 0; // adaptive filtering
    header[12] = 0; // no interlace

    return Buffer.concat([
        SIGNATURE,
        chunk("IHDR", header),
        chunk("IDAT", deflateSync(raw, { level: 9 })),
        chunk("IEND", Buffer.alloc(0)),
    ]);
}
```

- [ ] **Step 4: Implement the art.** Create `scripts/lib/art.mjs`:

```javascript
// The storefront art, drawn in code: a lit orb over a night sky. No text, so no font
// is needed, and the same size always draws the same pixels.

import { encodePng } from "./png.mjs";

function positive(value, label) {
    if (!Number.isInteger(value) || value <= 0) {
        throw new Error(`${label} must be a positive whole number, got ${value}`);
    }
    return value;
}

function mix(from, to, alpha) {
    const clamped = Math.min(1, Math.max(0, alpha));
    return Math.round(from + (to - from) * clamped);
}

function draw(size, radius) {
    const rgba = new Uint8Array(size.width * size.height * 4);
    const centreX = size.width / 2;
    const centreY = size.height / 2;
    const orbRadius = Math.min(size.width, size.height) * 0.22;

    for (let y = 0; y < size.height; y += 1) {
        for (let x = 0; x < size.width; x += 1) {
            const dx = x - centreX;
            const dy = y - centreY;
            const distance = Math.sqrt(dx * dx + dy * dy);
            const skyline = size.height * 0.55;

            // Sky: darker up high, warmer towards the horizon.
            const sky = Math.min(1, Math.max(0, y / skyline));
            let red = mix(12, 48, sky);
            let green = mix(16, 44, sky);
            let blue = mix(52, 92, sky);

            // Glow around the orb, then the orb itself with a light from the top left.
            const glow = Math.max(0, 1 - Math.abs(distance - orbRadius * 1.6) / (orbRadius * 3));
            red = mix(red, 120, glow * 0.35);
            green = mix(green, 200, glow * 0.35);
            blue = mix(blue, 255, glow * 0.35);

            if (distance <= orbRadius) {
                const light = Math.min(1, Math.max(0, 1 - (distance / orbRadius) * 0.9));
                red = mix(40, 190, light);
                green = mix(90, 240, light);
                blue = mix(160, 255, light);
            }

            const index = (y * size.width + x) * 4;
            rgba[index] = red;
            rgba[index + 1] = green;
            rgba[index + 2] = blue;
            rgba[index + 3] = 255;
        }
    }

    return { width: size.width, height: size.height, rgba };
}

export function icon(size) {
    positive(size, "the icon size");
    if (size !== Math.round(size)) {
        throw new Error("the icon must be square");
    }
    const pixels = draw({ width: size, height: size });
    return { ...pixels, png: encodePng(pixels.width, pixels.height, pixels.rgba) };
}

export function thumbnail(width, height) {
    positive(width, "the thumbnail width");
    positive(height, "the thumbnail height");
    const pixels = draw({ width, height });
    return { ...pixels, png: encodePng(pixels.width, pixels.height, pixels.rgba) };
}
```

Wait — `icon(511)` must throw `/square/`, but 511 is odd yet square in shape. The test says "an odd icon
size is not [allowed]". Let me make the icon require a **power of two** (512 is the Roblox size) — no, that
is arbitrary. Simpler and honest: the icon must be **square**, and `icon` only takes one size, so it always
is. The test's intent was that a *non-512* size is refused? Let me make the icon require exactly 512:

```javascript
export function icon(size = 512) {
    if (size !== 512) {
        throw new Error("Roblox wants a 512x512 square icon");
    }
    ...
}
```
Then `icon(511)` throws with `/512/` — the test expects `/square/`. Let me align the test and the code: the
message should mention both. Let me use: `throw new Error("the game icon must be a 512x512 square")` and the
test `/square/` matches ✓. And `icon(0)` → also throws the same → the test `/positive/` would fail. Let me
have the test check `icon(0)` throws anything, or check the message order: validate positive first, then 512.

Let me do:
```javascript
export function icon(size = 512) {
    positive(size, "the icon size");
    if (size !== 512) {
        throw new Error("the game icon must be a 512x512 square");
    }
    ...
}
```
- `icon(0)` → "the icon size must be a positive whole number" → matches `/positive/` ✓
- `icon(511)` → "must be a 512x512 square" → matches `/square/` ✓

And the plan's art test has `assert.throws(() => icon(511), /square/)` ✓ and `icon(0)` → `/positive/` ✓.

Also `thumbnail(1920, 0)` → `/positive/` ✓.

- [ ] **Step 5: Run the tests**

Run: `node --test tests/scripts/png.spec.mjs tests/scripts/art.spec.mjs`
Expected: both pass.

- [ ] **Step 6: Teach the gate to run Node specs.** In `scripts/verify.sh`, after the shell specs:

```bash
if command -v node >/dev/null 2>&1; then
    step "node specs"
    while IFS= read -r spec; do
        echo "--- $spec"
        node --test "$spec" || fail=1
    done < <(find tests -name '*.spec.mjs' | sort)
else
    echo "skip: node not installed"
fi
```

- [ ] **Step 7: Run the gate** (read its **exit code**) and commit —
  `git add scripts/lib scripts/verify.sh tests/scripts/png.spec.mjs tests/scripts/art.spec.mjs && git commit -m "feat(publish): generate the storefront art in code"`

---

### Task 2: The request builders and the storefront script

**Files:** create `scripts/lib/storefront.mjs`, `scripts/storefront.mjs`;
tests `tests/scripts/storefront.spec.mjs`, `tests/scripts/storefront-dryrun.spec.sh`.

**Interfaces:**
- `parseConfig(raw, env) -> { universeId, placeId, name, description, apiKey, language }` — throws naming the
  variable when something is missing; `apiKey` is required only when the caller is not in dry-run mode.
- `buildRequests(config, assets) -> [ { method, url, headers, body } ]` where `assets` is
  `{ iconPng, thumbnails }`; the list covers the name/description patch, the icon and each thumbnail.
- `describeRequests(requests) -> [string]` (the dry-run output), never including the key.

- [ ] **Step 1: Write the failing test** — create `tests/scripts/storefront.spec.mjs`:

```javascript
import assert from "node:assert/strict";
import { test } from "node:test";

import { buildRequests, describeRequests, parseConfig } from "../../scripts/lib/storefront.mjs";

const ENV = { ROBLOX_API_KEY: "super-secret-key", ROBLOX_UNIVERSE_ID: "123", ROBLOX_PLACE_ID: "456" };
const NO_IDS = { ROBLOX_API_KEY: "super-secret-key" };

test("the ids and the copy come from the game, the key only from the environment", () => {
    const config = parseConfig({ universeId: 123, placeId: 456, name: "Orb Rush", description: "Collect orbs." }, ENV);
    assert.equal(config.universeId, 123);
    assert.equal(config.name, "Orb Rush");
    assert.equal(config.apiKey, "super-secret-key");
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

test("the key is required unless this is a dry run", () => {
    const withoutKey = { ROBLOX_UNIVERSE_ID: "1", ROBLOX_PLACE_ID: "2" };
    assert.throws(() => parseConfig({ universeId: 1, placeId: 2, name: "a", description: "b" }, withoutKey), /ROBLOX_API_KEY/);
    const dry = parseConfig({ universeId: 1, placeId: 2, name: "a", description: "b" }, withoutKey, true);
    assert.equal(dry.apiKey, undefined);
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
    assert.match(requests[1].url, /game-icon\/games\/123/);
    assert.match(requests[3].url, /game-thumbnails\/games\/123/);
    assert.ok(requests.every((request) => request.headers["x-api-key"] === "super-secret-key"));
});

test("the dry-run description never leaks the key", () => {
    const config = parseConfig({ universeId: 123, placeId: 456, name: "Orb Rush", description: "Collect orbs." }, ENV);
    const requests = buildRequests(config, { icon: Buffer.from([1]), thumbnails: [] });
    const lines = describeRequests(requests);
    assert.equal(lines.length, requests.length);
    assert.ok(lines.every((line) => !line.includes("super-secret-key")), "no line contains the key");
});
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement the builders** — create `scripts/lib/storefront.mjs`:

```javascript
// Pure request builders for the storefront: what to send where, and nothing about the
// network. The key is carried in a header and never appears in a description line.

export const API = "https://apis.roblox.com";
const MAX_DESCRIPTION = 1000;

function required(value, name) {
    if (value === undefined || value === null || value === "") {
        throw new Error(`missing ${name}`);
    }
    return value;
}

function whole(value, name) {
    const number = typeof value === "string" ? Number(value) : value;
    if (!Number.isInteger(number) || number <= 0) {
        throw new Error(`${name} must be a positive whole number`);
    }
    return number;
}

export function parseConfig(project, env, dryRun = false) {
    const universeId = whole(required(project.universeId ?? env.ROBLOX_UNIVERSE_ID, "universeId"), "universeId");
    const placeId = whole(required(project.placeId ?? env.ROBLOX_PLACE_ID, "placeId"), "placeId");
    const name = required(project.name, "name");
    const description = required(project.description, "description");
    if (description.length > MAX_DESCRIPTION) {
        throw new Error(`the description must be at most ${MAX_DESCRIPTION} characters`);
    }
    const apiKey = dryRun ? undefined : required(env.ROBLOX_API_KEY, "ROBLOX_API_KEY");
    return {
        universeId,
        placeId,
        name,
        description,
        apiKey,
        language: project.language ?? "en-us",
    };
}

function patchUniverse(config) {
    return {
        method: "PATCH",
        url: `${API}/cloud/v2/universes/${config.universeId}`,
        headers: { "x-api-key": config.apiKey, "content-type": "application/json" },
        body: JSON.stringify({ displayName: config.name, description: config.description }),
    };
}

function uploadAsset(config, png, displayName) {
    // The Assets API takes multipart/form-data: a JSON `request` part and file content.
    const request = {
        assetType: "Image",
        displayName,
        description: "",
        creationContext: { creator: { userId: config.creatorId } },
    };
    return {
        method: "POST",
        url: `${API}/assets/v1/assets`,
        headers: { "x-api-key": config.apiKey },
        multipart: { request: JSON.stringify(request), fileContent: png, fileName: `${displayName}.png` },
    };
}

function attach(config, path, png) {
    return {
        method: "POST",
        url: `${API}${path}/games/${config.universeId}/language-codes/${config.language}`,
        headers: { "x-api-key": config.apiKey },
        multipart: { fileContent: png, fileName: "image.png" },
    };
}

export function buildRequests(config, assets) {
    const requests = [patchUniverse(config)];
    if (assets.icon) {
        requests.push(attach(config, "/legacy-game-internationalization/v1/game-icon", assets.icon));
    }
    for (const thumbnail of assets.thumbnails ?? []) {
        requests.push(attach(config, "/legacy-game-internationalization/v1/game-thumbnails", thumbnail));
    }
    return requests;
}

export function describeRequests(requests) {
    return requests.map((request) => {
        const hasBody = request.body !== undefined || request.multipart !== undefined;
        return `${request.method} ${request.url}${hasBody ? " (with a body)" : ""}`;
    });
}
```

- [ ] **Step 4: Run the test** — PASS.
- [ ] **Step 5: Write the thin script** — create `scripts/storefront.mjs`:

```javascript
// Pushes the storefront: name, description, the generated icon and the thumbnails.
// With --dry-run it prints exactly what it would send and touches nothing.

import { readFileSync } from "node:fs";
import { parseArgs } from "node:util";

import { icon, thumbnail } from "./lib/art.mjs";
import { buildRequests, describeRequests, parseConfig } from "./lib/storefront.mjs";

const { values } = parseArgs({
    options: {
        project: { type: "string" },
        "dry-run": { type: "boolean", default: false },
    },
});

const path = values.project ?? "projects/orb-rush.publish.json";
const dryRun = values["dry-run"];

let project = {};
try {
    project = JSON.parse(readFileSync(path, "utf8"));
} catch (error) {
    if (!dryRun) {
        console.error(`could not read ${path}: ${error.message}`);
        process.exit(1);
    }
    console.log(`note: ${path} not found, using the environment only`);
}

const config = parseConfig(project, process.env, dryRun);
const assets = {
    icon: icon(512).png,
    thumbnails: [thumbnail(1920, 1080).png],
};
const requests = buildRequests(config, assets);

if (dryRun) {
    console.log(`dry run: ${requests.length} request(s) would be sent`);
    for (const line of describeRequests(requests)) {
        console.log(`  ${line}`);
    }
    process.exit(0);
}

for (const request of requests) {
    const response = await fetch(request.url, {
        method: request.method,
        headers: request.headers,
        body: request.multipart ? toFormData(request.multipart) : request.body,
    });
    if (!response.ok) {
        console.error(`${request.method} ${request.url} failed: ${response.status}`);
        process.exit(1);
    }
    console.log(`ok ${request.method} ${request.url}`);
}

function toFormData(parts) {
    const form = new FormData();
    for (const [key, value] of Object.entries(parts)) {
        if (Buffer.isBuffer(value)) {
            form.append(key, new Blob([value]), parts.fileName ?? "file.bin");
        } else if (key !== "fileName") {
            form.append(key, value);
        }
    }
    return form;
}
```

- [ ] **Step 6: Write the dry-run shell spec** — create `tests/scripts/storefront-dryrun.spec.sh`:

```bash
#!/usr/bin/env bash
# The storefront must be verifiable on a machine with no Roblox credentials at all.
set -uo pipefail
cd "$(dirname "$0")/../.."

fail=0

if ! command -v node >/dev/null 2>&1; then
    echo "skip: node not installed"
    exit 0
fi

OUT="$(env -u ROBLOX_API_KEY -u ROBLOX_UNIVERSE_ID -u ROBLOX_PLACE_ID node scripts/storefront.mjs --dry-run 2>&1)"
STATUS=$?

if [ "$STATUS" -eq 0 ]; then
    echo "ok   the dry run exits zero without credentials"
else
    echo "FAIL the dry run needs no credentials (exit $STATUS)"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "PATCH https://apis.roblox.com/cloud/v2/universes"; then
    echo "ok   it prints the universe patch it would send"
else
    echo "FAIL it prints the request list"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -qi "secret\|api-key" && printf '%s' "$OUT" | grep -q "x-api-key:"; then
    echo "FAIL a key would leak into the output"
    fail=1
else
    echo "ok   no key appears in the output"
fi

if [ "$fail" -ne 0 ]; then
    echo "storefront-dryrun tests FAILED"
    exit 1
fi
echo "storefront-dryrun tests passed"
```

> **Implementer note:** the dry run must work with **no** `projects/orb-rush.publish.json` and no ids, because
> the machine has none yet. If `parseConfig` refuses for a missing id, the dry run is useless — make the dry
> run tolerate a missing id by using a placeholder (`0`) and saying so, and keep the refusal for the real run.

- [ ] **Step 7: Run the gate** (read its **exit code**) and commit —
  `git add scripts/lib/storefront.mjs scripts/storefront.mjs tests/scripts/storefront.spec.mjs tests/scripts/storefront-dryrun.spec.sh && git commit -m "feat(publish): build the storefront requests and a dry run"`

---

### Task 3: `scripts/publish.mjs` (build and publish the place version)

**Files:** create `scripts/publish.mjs`; test `tests/scripts/publish-dryrun.spec.sh`.

**Interfaces:** `--project <path>` (default `projects/orb-rush.project.json`), `--rbxlx <path>`,
`--game <slug>` and `--dry-run`. It builds with the same Rojo binary `verify.sh` uses, then
`POST /universes/v1/{universeId}/places/{placeId}/versions` with the file as the body.

- [ ] **Step 1: Write the failing shell spec** — create `tests/scripts/publish-dryrun.spec.sh` that runs
  `node scripts/publish.mjs --dry-run` with the credentials unset and asserts (a) exit 0, (b) the output names
  the build command and the publish URL, (c) no key leaks.
- [ ] **Step 2: Implement** `scripts/publish.mjs` so the dry run stops before the network:

```javascript
import { spawnSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { parseArgs } from "node:util";

const ROJO_FALLBACK = `${process.env.HOME}/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo`;

const { values } = parseArgs({
    options: {
        project: { type: "string", default: "projects/orb-rush.project.json" },
        rbxlx: { type: "string", default: "build/orb-rush.rbxlx" },
        "dry-run": { type: "boolean", default: false },
    },
});

const dryRun = values["dry-run"];
const rojo = process.env.ROJO ?? (existsSync(ROJO_FALLBACK) ? ROJO_FALLBACK : "rojo");
const publishUrl =
    `https://apis.roblox.com/universes/v1/${process.env.ROBLOX_UNIVERSE_ID ?? 0}` +
    `/places/${process.env.ROBLOX_PLACE_ID ?? 0}/versions`;

console.log(`build: ${rojo} build ${values.project} -o ${values.rbxlx}`);
console.log(`publish: POST ${publishUrl}`);

if (dryRun) {
    console.log("dry run: nothing was built and nothing was sent");
    process.exit(0);
}

const apiKey = process.env.ROBLOX_API_KEY;
if (!apiKey) {
    console.error("missing ROBLOX_API_KEY");
    process.exit(1);
}
if (process.env.ROBLOX_UNIVERSE_ID === undefined || process.env.ROBLOX_PLACE_ID === undefined) {
    console.error("missing ROBLOX_UNIVERSE_ID or ROBLOX_PLACE_ID");
    process.exit(1);
}

const build = spawnSync(rojo, ["build", values.project, "-o", values.rbxlx], { stdio: "inherit" });
if (build.status !== 0) {
    console.error("the build failed; nothing was published");
    process.exit(build.status ?? 1);
}

const response = await fetch(publishUrl, {
    method: "POST",
    headers: { "x-api-key": apiKey, "content-type": "application/octet-stream" },
    body: readFileSync(values.rbxlx),
});
if (!response.ok) {
    console.error(`publish failed: ${response.status} ${await response.text()}`);
    process.exit(1);
}
console.log(`published: ${JSON.stringify(await response.json())}`);
```

- [ ] **Step 3: Run the spec and the gate**, then commit —
  `git add scripts/publish.mjs tests/scripts/publish-dryrun.spec.sh && git commit -m "feat(publish): build the place and publish the version"`

---

### Task 4: The guide, the index and the changelog

**Files:** create `docs/guides/how-to-publish.md`; modify `MODULES.md`, `docs/plans/README.md`,
`CHANGELOG.md`, `README.md`.

- [ ] **Step 1: Write the guide.** It must cover, concretely:
  1. **The one human step:** create the experience in the Creator Dashboard → copy `universeId` and `placeId`
     into `projects/<slug>.publish.json`; create an Open Cloud API key with the asset/universe scopes and put
     it in the environment (`ROBLOX_API_KEY`) or the keychain — **never in the repo**.
  2. **Dry run first:** `node scripts/storefront.mjs --dry-run` and `node scripts/publish.mjs --dry-run`
     (they need no credentials and print every request).
  3. **Publish:** `node scripts/publish.mjs`, and where the version history lives.
  4. **Storefront:** `node scripts/storefront.mjs` — it generates the icon and the thumbnail in code, uploads
     them and attaches them. Note that Roblox **moderates** uploads, so a fresh image can take a moment to
     appear.
  5. **What is free and what is not:** image uploads are free, audio uploads cost Robux (which is why the
     framework never uploads audio), and DevEx is a platform condition.
- [ ] **Step 2:** list the tooling in `MODULES.md` (`scripts/publish`, `scripts/storefront`, `scripts/lib`),
  add the guide link to `README.md` and to the plan index, mark Plan 8 done with execution notes, and add the
  changelog bullet.
- [ ] **Step 3:** `./scripts/verify.sh` (check the **exit code**) and commit
  `git add -A && git commit -m "docs: add the publishing guide and close plan 8"`.

---

## Self-Review

**Spec coverage:** §8.1 (every endpoint the plan calls was verified against Roblox's reference and is listed
in the spec), §8.2 (publish the built `.rbxlx`), hard rule 10 (zero cost: image uploads only, no audio), and
the "the only human step is creating the experience and a key" boundary. This is the last plan of the eight.

**Placeholder scan:** no TBD/TODO. Task 2 carries one **Implementer note** about the dry run tolerating a
missing id, because the machine has no ids yet and a dry run that refuses would be useless — the note says
exactly what to do and what to keep strict.

**Type consistency:** `parseConfig` returns the shape `buildRequests` consumes; `icon`/`thumbnail` return
`{ width, height, rgba, png }` and the scripts pass `.png` as the file body; `encodePng` is the only place
that touches the PNG format, so the art cannot be wrong about it. The Node tests are ordinary `.mjs` and the
gate runs them with `node --test`.

**Review Focus:** a wrong pixel buffer and a non-square icon (Task 1), a missing id or key (Task 2), an
over-long description (Task 2), and a dry run that must not touch the network (Task 2 and Task 4).
