// Discovers framework capabilities, dependencies, realms, and existing games directly
// from the repository so any AI client sees the live state without stale docs.

import { existsSync, readdirSync, readFileSync } from "node:fs";
import path from "node:path";

function parseDepends(source) {
    const match = source.match(/Depends\s*=\s*\{([^}]*)\}/);
    if (!match) {
        return [];
    }
    return [...match[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((m) => m[1]);
}

function parsePriority(source) {
    const match = source.match(/Priority\s*=\s*(-?\d+)/);
    return match ? Number(match[1]) : 0;
}

function parseDescription(source) {
    const lines = source.split(/\r?\n/);
    const comments = [];
    for (const line of lines) {
        if (line.startsWith("--!strict")) {
            continue;
        }
        if (line.startsWith("--")) {
            const text = line.replace(/^--\s?/, "").trim();
            if (text) {
                comments.push(text);
            }
        } else if (line.trim() === "") {
            if (comments.length > 0) {
                break;
            }
        } else {
            break;
        }
    }
    return comments.join(" ");
}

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

export function listGames(repoRoot) {
    const gamesDir = path.join(repoRoot, "src", "games");
    if (!existsSync(gamesDir)) {
        return [];
    }

    return readdirSync(gamesDir, { withFileTypes: true })
        .filter((d) => d.isDirectory())
        .sort((a, b) => a.name.localeCompare(b.name))
        .map((entry) => {
            const slug = entry.name;
            const manifestPath = path.join(gamesDir, slug, "shared", "Game.lua");
            if (!existsSync(manifestPath)) {
                return null;
            }
            const source = readFileSync(manifestPath, "utf8");
            const nameMatch = source.match(/Name\s*=\s*"([^"]+)"/);
            const capsBlock = source.match(/Capabilities\s*=\s*\{([\s\S]*?)\n\s*\}/);
            const capabilities = capsBlock
                ? [...capsBlock[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((m) => m[1])
                : [];
            return {
                slug,
                name: nameMatch ? nameMatch[1] : slug,
                capabilities,
                hasProject: existsSync(path.join(repoRoot, "projects", `${slug}.project.json`)),
                hasPublish: existsSync(path.join(repoRoot, "projects", `${slug}.publish.json`)),
            };
        })
        .filter(Boolean);
}
