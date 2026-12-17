// Builds every game in the repo and checks the shape of each built place. The gate can
// otherwise only prove that Rojo *can* build: a host that came out as a ModuleScript, a
// capability the manifest declares but the project never maps, or a leftover of the
// deleted layout would only show up in Studio (or in a boot crash).
//
// It walks `src/games`, so a new game is checked without touching this file — and the
// capability list comes from each game's own manifest, never from a list kept here.

import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync } from "node:fs";
import { test } from "node:test";

function rojo() {
    if (process.env.ROJO) {
        return process.env.ROJO;
    }
    const home = process.env.USERPROFILE || process.env.HOME || "";
    const rokitBin = process.platform === "win32" ? `${home}/.rokit/bin/rojo.exe` : `${home}/.rokit/bin/rojo`;
    if (home && existsSync(rokitBin)) {
        return rokitBin;
    }
    const fallback = `${home}/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo`;
    if (home && existsSync(fallback)) {
        return fallback;
    }
    const locator = process.platform === "win32" ? "where" : "which";
    const found = spawnSync(locator, ["rojo"], { encoding: "utf8" });
    const first = (found.stdout ?? "")
        .split(/\r?\n/)
        .map((line) => line.trim())
        .find(Boolean);
    return first || undefined;
}

// `<Item class="X">` whose name property is the one we want.
function hasItem(xml, klass, name) {
    const pattern = new RegExp(
        `<Item class="${klass}"[^>]*>\\s*<Properties>[\\s\\S]{0,300}?<string name="Name">${name}</string>`
    );
    return pattern.test(xml);
}

function games() {
    return readdirSync("src/games", { withFileTypes: true })
        .filter((entry) => entry.isDirectory())
        .map((entry) => ({
            slug: entry.name,
            manifest: `src/games/${entry.name}/shared/Game.lua`,
            project: `projects/${entry.name}.project.json`,
        }))
        .filter((game) => existsSync(game.manifest) && existsSync(game.project));
}

function declaredCapabilities(manifest) {
    const block = readFileSync(manifest, "utf8").match(/Capabilities = \{([\s\S]*?)\n\s*\}/);
    assert.ok(block, `${manifest} declares a Capabilities block`);
    return [...block[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((match) => match[1]);
}

const binary = rojo();
const found = games();

test("the repo has at least one game to check", () => {
    assert.ok(found.length > 0, "src/games holds a game");
});

for (const game of found) {
    test(`${game.slug}: the built place can run`, { skip: binary === undefined }, () => {
        const built = `build/${game.slug}.place-structure.rbxlx`;
        mkdirSync("build", { recursive: true });
        const build = spawnSync(binary, ["build", game.project, "-o", built], { encoding: "utf8" });
        assert.equal(build.status, 0, `rojo build failed for ${game.slug}:\n${build.stdout}\n${build.stderr}`);

        try {
            const xml = readFileSync(built, "utf8");

            // The two hosts must be runnable instances: a ModuleScript would never run.
            assert.ok(hasItem(xml, "Script", "Bootstrap"), "the server host is a Script");
            assert.ok(hasItem(xml, "LocalScript", "Bootstrap"), "the client host is a LocalScript");

            // The framework the hosts require.
            assert.ok(hasItem(xml, "ModuleScript", "Runner"), "the realm runner is mapped");
            assert.ok(hasItem(xml, "ModuleScript", "Game"), "the game manifest is mapped");

            // Every capability the manifest declares must be mapped, or the boot dies.
            for (const capability of declaredCapabilities(game.manifest)) {
                assert.ok(hasItem(xml, "ModuleScript", capability), `capability ${capability} is mapped`);
            }

            // And every realm the capability is *written* for must be mapped too: a
            // capability that loses only its server mapping falls back to a descriptor
            // that does nothing, which a name-only check would not notice.
            const project = readFileSync(game.project, "utf8");
            for (const capability of declaredCapabilities(game.manifest)) {
                for (const realm of ["shared", "server", "client"]) {
                    if (existsSync(`src/framework/capabilities/${capability}/${realm}`)) {
                        assert.ok(
                            project.includes(`capabilities/${capability}/${realm}`),
                            `capability ${capability}'s ${realm} part is mapped`
                        );
                    }
                }
            }

            // A spawn is Worldgen's to place, never hand-authored in the place.
            assert.ok(!xml.includes(">SpawnLocation<"), "no hand-placed spawn is shipped");

            // The deleted layout must not come back.
            for (const legacy of ["Shared", "Server", "Client"]) {
                assert.ok(!hasItem(xml, "Folder", legacy), `the legacy ${legacy} folder is gone`);
            }
        } finally {
            rmSync(built, { force: true });
        }
    });
}
