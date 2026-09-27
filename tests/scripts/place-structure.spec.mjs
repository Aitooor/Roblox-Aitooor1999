// Builds Orb Rush and checks the shape of the built place. The gate can otherwise only
// prove that Rojo *can* build: a host that came out as a ModuleScript, a capability the
// manifest declares but the project never maps, or a leftover of the deleted layout
// would only show up in Studio (or in a boot crash) — which is what this catches.

import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, readFileSync, rmSync } from "node:fs";
import { test } from "node:test";

const GAME = "src/games/orb-rush/shared/Game.lua";
const BUILT = "build/place-structure.rbxlx";

function rojo() {
    if (process.env.ROJO) {
        return process.env.ROJO;
    }
    const fallback = `${process.env.HOME}/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo`;
    if (existsSync(fallback)) {
        return fallback;
    }
    const found = spawnSync("command", ["-v", "rojo"], { shell: true, encoding: "utf8" });
    const path = (found.stdout ?? "").trim();
    return path === "" ? undefined : path;
}

// `<Item class="X">` whose name property is the one we want.
function hasItem(xml, klass, name) {
    const pattern = new RegExp(
        `<Item class="${klass}"[^>]*>\\s*<Properties>[\\s\\S]{0,300}?<string name="Name">${name}</string>`
    );
    return pattern.test(xml);
}

// The capabilities come from the game's own manifest, never from a list kept here: a
// hardcoded list is what let an unmapped capability pass this check before.
function declaredCapabilities() {
    const manifest = readFileSync(GAME, "utf8");
    const block = manifest.match(/Capabilities = \{([\s\S]*?)\n\s*\}/);
    assert.ok(block, `${GAME} declares a Capabilities block`);
    return [...block[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((match) => match[1]);
}

const capabilities = declaredCapabilities();
const binary = rojo();

test("the manifest declares capabilities", () => {
    assert.ok(capabilities.length > 0, "the game composes at least one capability");
});

test("the hosted game builds and its instances are what makes it run", { skip: binary === undefined }, () => {
    mkdirSync("build", { recursive: true });
    const build = spawnSync(binary, ["build", "projects/orb-rush.project.json", "-o", BUILT], { encoding: "utf8" });
    assert.equal(build.status, 0, `rojo build failed:\n${build.stdout}\n${build.stderr}`);

    try {
        const xml = readFileSync(BUILT, "utf8");

        // The two hosts must be runnable instances: a ModuleScript would never run.
        assert.ok(hasItem(xml, "Script", "Bootstrap"), "the server host is a Script");
        assert.ok(hasItem(xml, "LocalScript", "Bootstrap"), "the client host is a LocalScript");

        // The framework the hosts require.
        assert.ok(hasItem(xml, "ModuleScript", "Runner"), "the realm runner is mapped");
        assert.ok(hasItem(xml, "ModuleScript", "Game"), "the game manifest is mapped");

        // Every capability the manifest declares must be mapped, or the boot dies.
        for (const capability of capabilities) {
            assert.ok(hasItem(xml, "ModuleScript", capability), `capability ${capability} is mapped`);
        }

        // The deferred world: no SpawnLocation is authored, Worldgen makes one.
        assert.ok(!xml.includes(">SpawnLocation<"), "no hand-placed spawn is shipped");

        // The deleted layout must not come back.
        for (const legacy of ["Shared", "Server", "Client"]) {
            assert.ok(!hasItem(xml, "Folder", legacy), `the legacy ${legacy} folder is gone`);
        }
    } finally {
        rmSync(BUILT, { force: true });
    }
});
