// Discovers framework capabilities, dependencies, realms, and existing games directly
// from the repository so any AI client sees the live state without stale docs.

import { existsSync, readdirSync, readFileSync } from "node:fs";
import path from "node:path";
import { parseDepends, parseDescription, parsePriority } from "./registry-parse.mjs";

export { listGames } from "./registry-games.mjs";

export function listCapabilities(repoRoot) {
    const baseDir = path.join(repoRoot, "src", "framework", "capabilities");
    if (!existsSync(baseDir)) {
        return [];
    }

    const entries = readdirSync(baseDir, { withFileTypes: true })
        .filter((d) => d.isDirectory())
        .sort((a, b) => a.name.localeCompare(b.name));

    return entries
        .map((entry) => {
            const id = entry.name;
            const capDir = path.join(baseDir, id);
            const descriptorPath = path.join(capDir, "shared", "init.lua");
            if (!existsSync(descriptorPath)) {
                return null;
            }
            const source = readFileSync(descriptorPath, "utf8");
            const realms = ["shared", "server", "client"].filter((r) => existsSync(path.join(capDir, r)));
            const sharedModules = readdirSync(path.join(capDir, "shared"))
                .filter((f) => f.endsWith(".lua") && f !== "init.lua")
                .map((f) => f.replace(/\.lua$/, ""))
                .sort();

            return {
                id,
                depends: parseDepends(source),
                priority: parsePriority(source),
                realms,
                sharedModules,
                description: parseDescription(source),
            };
        })
        .filter(Boolean);
}

export function getCapabilityDetails(repoRoot, id) {
    const all = listCapabilities(repoRoot);
    const cap = all.find((c) => c.id === id);
    if (!cap) {
        throw new Error(`Unknown capability '${id}'. Available: ${all.map((c) => c.id).join(", ")}`);
    }

    const capDir = path.join(repoRoot, "src", "framework", "capabilities", id);
    const descriptor = readFileSync(path.join(capDir, "shared", "init.lua"), "utf8");
    const modules = {};
    for (const mod of cap.sharedModules) {
        modules[mod] = readFileSync(path.join(capDir, "shared", `${mod}.lua`), "utf8");
    }

    return {
        ...cap,
        descriptor,
        modules,
    };
}

export function resolveDependencies(repoRoot, requestedIds) {
    const all = listCapabilities(repoRoot);
    const byId = new Map(all.map((c) => [c.id, c]));

    const visited = new Set();
    const ordered = [];

    function visit(id) {
        if (visited.has(id)) {
            return;
        }
        const cap = byId.get(id);
        if (!cap) {
            throw new Error(`Unknown capability '${id}'. Available: ${all.map((c) => c.id).join(", ")}`);
        }
        visited.add(id);
        for (const dep of cap.depends) {
            visit(dep);
        }
        ordered.push(id);
    }

    for (const id of requestedIds) {
        visit(id);
    }

    return ordered;
}
