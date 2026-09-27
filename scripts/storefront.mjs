// Pushes the storefront: name, description, the generated icon and the thumbnails.
// With --dry-run it prints exactly what it would send and touches nothing.
//
// The key comes from ROBLOX_API_KEY or the macOS keychain (service
// "roblox-open-cloud"), never from a file in the repo.

import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { parseArgs } from "node:util";

import { icon, thumbnail } from "./lib/art.mjs";
import { universeIdForPlace } from "./lib/ids.mjs";
import { readKeychain } from "./lib/keychain.mjs";
import { buildRequests, describeRequests, parseConfig } from "./lib/storefront.mjs";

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

// The place id is enough: the universe id is a public lookup. A dry run stays offline.
if (!dryRun && project.universeId === undefined && project.placeId !== undefined) {
    try {
        project = { ...project, universeId: await universeIdForPlace(project.placeId) };
        console.log(`universe: ${project.universeId} (looked up from place ${project.placeId})`);
    } catch (error) {
        console.error(error.message);
        process.exit(1);
    }
}

const config = parseConfig(project, process.env, { dryRun, readKeychain });
const assets = { icon: icon(512).png, thumbnails: [thumbnail(1920, 1080).png] };
const requests = buildRequests(config, assets);

if (config.keySource) {
    console.log(`key: from ${config.keySource}`);
}

if (dryRun) {
    console.log(`dry run: ${requests.length} request(s) would be sent, and nothing was`);
    for (const line of describeRequests(requests)) {
        console.log(`  ${line}`);
    }
    process.exit(0);
}

function toFormData(parts) {
    const form = new FormData();
    for (const [key, value] of Object.entries(parts)) {
        if (key === "fileName") {
            continue;
        }
        if (Buffer.isBuffer(value)) {
            form.append(key, new Blob([value]), parts.fileName ?? "file.bin");
        } else {
            form.append(key, value);
        }
    }
    return form;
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
