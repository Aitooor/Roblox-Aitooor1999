// Pushes the storefront: the name and the description, plus the art written to disk for the one
// manual drag Roblox still requires. With --dry-run it prints exactly what it would do and touches
// nothing.
//
// The key comes from ROBLOX_API_KEY or the macOS keychain (service
// "roblox-open-cloud"), never from a file in the repo.

import { readFileSync } from "node:fs";
import { basename } from "node:path";
import { parseArgs } from "node:util";

import { icon, thumbnail } from "./lib/art.mjs";
import { universeIdForPlace } from "./lib/ids.mjs";
import { readKeychain } from "./lib/keychain.mjs";
import { buildRequests, describeRequests, parseConfig } from "./lib/storefront.mjs";
import { writeArt } from "./lib/art-files.mjs";

const { values } = parseArgs({
    options: {
        project: { type: "string", default: "projects/orb-rush.publish.json" },
        "dry-run": { type: "boolean", default: false },
    },
});

const dryRun = values["dry-run"];

let project = {};
try {
    project = JSON.parse(readFileSync(values.project, "utf8"));
} catch (error) {
    if (!dryRun) {
        console.error(`could not read ${values.project}: ${error.message}`);
        process.exit(1);
    }
    console.log(`note: ${values.project} not found, using the environment only`);
}

if (dryRun) {
    project = { name: "(dry run)", description: "(dry run)", ...project };
}

// Roblox has no API for the main icon or for the thumbnails (the internationalization API only
// handles *localized* art), so the generated PNGs are written out for the one manual drag. This
// happens **before** the ids and the network, because the art needs neither: a game whose
// experience does not exist yet can still have its art ready.
const slug = basename(values.project).replace(/\.publish\.json$/, "");
const art = [
    { name: "icon-512.png", size: "512x512", png: icon(slug, 512).png },
    { name: "thumbnail-1920x1080.png", size: "1920x1080", png: thumbnail(slug, 1920, 1080).png },
];
const written = writeArt(`build/storefront/${slug}`, art, { dryRun });

// The place id is enough: the universe id is a public lookup. A dry run stays offline, and an
// unset place id is not looked up at all — it is the thing that is missing.
const placeId = Number(project.placeId ?? 0);
const hasPlace = Number.isInteger(placeId) && placeId > 0;

if (!dryRun && !hasPlace) {
    console.error(
        "missing placeId: it is the number in the game's URL (roblox.com/games/<placeId>/<name>); the universe id is looked up from it"
    );
    process.exit(1);
}

if (!dryRun && project.universeId === undefined && hasPlace) {
    try {
        project = { ...project, universeId: await universeIdForPlace(project.placeId) };
        console.log(`universe: ${project.universeId} (looked up from place ${project.placeId})`);
    } catch (error) {
        console.error(error.message);
        process.exit(1);
    }
}

const config = parseConfig(project, process.env, { dryRun, readKeychain });
const requests = buildRequests(config);

if (config.keySource) {
    console.log(`key: from ${config.keySource}`);
}

if (dryRun) {
    console.log(`dry run: ${requests.length} request(s) would be sent, and nothing was`);
    for (const line of describeRequests(requests)) {
        console.log(`  ${line}`);
    }
    for (const file of written) {
        console.log(`  would write ${file.path} (${file.size})`);
    }
    console.log("  the icon and the thumbnails are a manual drag: the API has no endpoint for them");
    process.exit(0);
}

for (const request of requests) {
    const response = await fetch(request.url, {
        method: request.method,
        headers: request.headers,
        body: request.body,
    });
    if (!response.ok) {
        console.error(`${request.method} ${request.url} failed: ${response.status} ${await response.text()}`);
        process.exit(1);
    }
    console.log(`ok ${request.method} ${request.url}`);
}

for (const file of written) {
    console.log(`art: ${file.path} (${file.size}) — drag it in; the API cannot upload it`);
}
