// Builds the place with Rojo and publishes the version through Open Cloud. With
// --dry-run it prints the build command and the publish URL and touches nothing.
//
// The key comes from ROBLOX_API_KEY or the macOS keychain, never from a file.

import { spawnSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { parseArgs } from "node:util";

import { readKeychain } from "./lib/keychain.mjs";
import { universeIdForPlace } from "./lib/ids.mjs";
import { resolveKey } from "./lib/storefront.mjs";

const ROJO_FALLBACK = `${process.env.HOME}/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo`;

const { values } = parseArgs({
    options: {
        project: { type: "string", default: "projects/orb-rush.project.json" },
        publish: { type: "string", default: "projects/orb-rush.publish.json" },
        rbxlx: { type: "string", default: "build/orb-rush.rbxlx" },
        "dry-run": { type: "boolean", default: false },
    },
});

const dryRun = values["dry-run"];
const rojo = process.env.ROJO ?? (existsSync(ROJO_FALLBACK) ? ROJO_FALLBACK : "rojo");

// The ids live with the game (projects/<slug>.publish.json), as the guide says; the
// environment can override them, which is handy for a one-off.
let project = {};
try {
    project = JSON.parse(readFileSync(values.publish ?? "projects/orb-rush.publish.json", "utf8"));
} catch (error) {
    if (!dryRun) {
        console.error(`could not read the publish config: ${error.message}`);
        process.exit(1);
    }
}
let universeId = String(process.env.ROBLOX_UNIVERSE_ID ?? project.universeId ?? "0");
const placeId = String(process.env.ROBLOX_PLACE_ID ?? project.placeId ?? "0");

// Only the place id (the number in the game's URL) has to be known: the universe id is a
// public lookup, so nobody has to hunt for a second number.
if (universeId === "0" && placeId !== "0") {
    if (dryRun) {
        console.log(`universe: would be looked up from place ${placeId}`);
    } else {
        try {
            universeId = String(await universeIdForPlace(placeId));
            console.log(`universe: ${universeId} (looked up from place ${placeId})`);
        } catch (error) {
            console.error(error.message);
            process.exit(1);
        }
    }
}

// The endpoint requires the version type, and only `Published` makes the place live to players.
const publishUrl = `https://apis.roblox.com/universes/v1/${universeId}/places/${placeId}/versions?versionType=Published`;

console.log(`build: ${rojo} build ${values.project} -o ${values.rbxlx}`);
console.log(`publish: POST ${publishUrl}`);

if (dryRun) {
    console.log("dry run: nothing was built and nothing was sent");
    process.exit(0);
}

if (universeId === "0" || placeId === "0") {
    console.error(
        "missing the experience ids: the place id is the number in the game's URL; put it in the publish config or set ROBLOX_PLACE_ID"
    );
    process.exit(1);
}

let apiKey;
try {
    const resolved = resolveKey(process.env, readKeychain);
    apiKey = resolved.key;
    console.log(`key: from ${resolved.source}`);
} catch (error) {
    console.error(error.message);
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
