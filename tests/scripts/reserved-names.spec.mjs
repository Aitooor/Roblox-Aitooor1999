// The engine owns certain instance names, and a place folder that uses one is silently replaced on
// load. This is not a theory: a folder named `Capabilities` inside the framework tree came back as
// the engine's own `SecurityCapabilities`, so every `Framework.Capabilities.<x>` require pointed at
// an object that was not ours, every capability's server part failed to load, and the whole game
// never booted — while every structural check stayed green, because the tree in the project file
// was perfect.
//
// The check is on the project files, which is where the name is chosen.

import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { test } from "node:test";

const PROJECTS = "projects";

// Names the engine takes for itself. `Capabilities` is the one that cost a game.
const RESERVED = ["Capabilities", "SecurityCapabilities"];

function projectFiles() {
    return readdirSync(PROJECTS)
        .filter((name) => name.endsWith(".project.json"))
        .map((name) => join(PROJECTS, name));
}

function instanceNames(node, path = []) {
    const found = [];
    if (node && typeof node === "object") {
        for (const [key, value] of Object.entries(node)) {
            if (key.startsWith("$") || key === "name" || key === "tree") {
                continue;
            }
            if (value && typeof value === "object") {
                found.push({ name: key, path: [...path, key].join(".") });
                found.push(...instanceNames(value, [...path, key]));
            }
        }
    }
    return found;
}

test("every project has at least one instance to check", () => {
    const files = projectFiles();
    assert.ok(files.length > 0, "the repo has project files");
    const total = files.flatMap((file) => instanceNames(JSON.parse(readFileSync(file, "utf8")).tree));
    assert.ok(total.length > 20, "and they describe a real tree");
});

test("no project names an instance something the engine keeps for itself", () => {
    const offenders = [];
    for (const file of projectFiles()) {
        const tree = JSON.parse(readFileSync(file, "utf8")).tree;
        for (const entry of instanceNames(tree)) {
            if (RESERVED.includes(entry.name)) {
                offenders.push(`${file}: ${entry.path}`);
            }
        }
    }
    assert.deepEqual(
        offenders,
        [],
        "a reserved name is replaced by the engine on load, and every require through it breaks silently"
    );
});
