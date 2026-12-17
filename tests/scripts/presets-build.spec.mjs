// Generates a temporary game for every preset in mcp/lib/presets.mjs and verifies
// that Rojo builds a non-empty .rbxlx place file for each one.

import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { existsSync, mkdirSync, rmSync, statSync } from "node:fs";
import path from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import { createGame } from "../../mcp/lib/generator.mjs";
import { PRESETS } from "../../mcp/lib/presets.mjs";

const repoRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");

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

const binary = rojo();
const presetKeys = Object.keys(PRESETS);

test("presets registry is non-empty", () => {
    assert.ok(presetKeys.length > 0, "PRESETS holds at least one preset");
});

presetKeys.forEach((preset, index) => {
    test(`preset '${preset}': generates and builds with Rojo`, { skip: binary === undefined }, () => {
        const name = `ZzPreset${index}`;
        const { slug } = createGame(repoRoot, { name, preset, overwrite: true });
        const project = path.join(repoRoot, "projects", `${slug}.project.json`);
        const publish = path.join(repoRoot, "projects", `${slug}.publish.json`);
        const gameDir = path.join(repoRoot, "src", "games", slug);
        const buildDir = path.join(repoRoot, "build");
        const built = path.join(buildDir, `${slug}.rbxlx`);

        try {
            mkdirSync(buildDir, { recursive: true });
            const build = spawnSync(binary, ["build", project, "-o", built], {
                cwd: repoRoot,
                encoding: "utf8",
            });
            assert.equal(
                build.status,
                0,
                `rojo build failed for preset '${preset}':\n${build.stdout}\n${build.stderr}`
            );
            assert.ok(existsSync(built), `built place exists for preset '${preset}'`);
            assert.ok(statSync(built).size > 0, `built place is non-empty for preset '${preset}'`);
        } finally {
            rmSync(gameDir, { recursive: true, force: true });
            rmSync(project, { force: true });
            rmSync(publish, { force: true });
            rmSync(built, { force: true });
        }
    });
});
