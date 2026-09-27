// The framework finds the capability folder **by name** at boot (`FindFirstChild("Capability")`),
// and the name it looks for has to be the name the project actually maps.
//
// This is the gate that was missing when a folder called `Capabilities` was renamed to `Capability`:
// the rename covered the `require` paths but not the loaders, so the boot searched for a folder that
// no longer existed and every capability was "skipped". Nothing else looked, because a `require`
// path and a looked-up name are checked by different tools and neither compared the two.

import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
import { test } from "node:test";

const RUNNERS = ["src/framework/platform/server/Runner.lua", "src/framework/platform/client/Runner.lua"];

function projectFiles() {
    return readdirSync("projects")
        .filter((name) => name.endsWith(".project.json"))
        .map((name) => join("projects", name));
}

// Every name the loaders look for under `Framework`. `Framework` itself is excluded: that lookup
// finds the container, not something inside it, and the services are not our children either.
const NOT_OUR_CHILDREN = new Set(["Framework", "ReplicatedStorage", "ServerScriptService"]);

function lookedUpNames() {
    const names = new Set();
    for (const file of RUNNERS) {
        for (const match of readFileSync(file, "utf8").matchAll(/(?:FindFirstChild|WaitForChild)\("([^"]+)"\)/g)) {
            if (!NOT_OUR_CHILDREN.has(match[1])) {
                names.add(match[1]);
            }
        }
    }
    return [...names];
}

// Every name any project puts under a `Framework` folder.
function mappedNames(tree, found = new Set()) {
    for (const [key, value] of Object.entries(tree)) {
        if (key.startsWith("$") || typeof value !== "object") {
            continue;
        }
        if (key === "Framework") {
            for (const child of Object.keys(value)) {
                if (!child.startsWith("$")) {
                    found.add(child);
                }
            }
        }
        mappedNames(value, found);
    }
    return found;
}

test("the loaders look something up, or this check is asleep", () => {
    assert.ok(lookedUpNames().length > 0, "the runners find their folders by name");
});

test("every name a loader looks for is a name the projects actually map", () => {
    const names = lookedUpNames();
    const offenders = [];
    for (const file of projectFiles()) {
        const tree = JSON.parse(readFileSync(file, "utf8")).tree;
        const mapped = mappedNames(tree);
        for (const name of names) {
            if (!mapped.has(name)) {
                offenders.push(`${file}: no Framework.${name} (the loaders look for it)`);
            }
        }
    }
    assert.deepEqual(
        offenders,
        [],
        "a name the code looks up and a name the project maps must be the same name"
    );
});
