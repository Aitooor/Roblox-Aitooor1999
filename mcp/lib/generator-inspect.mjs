// Reading, inspecting and refreshing existing games.

import { existsSync, readFileSync } from "node:fs";
import path from "node:path";
import { buildRojoProject } from "./generator-rojo.mjs";
import { relPath, toSlug, writeLf } from "./generator-util.mjs";

function readGameManifest(repoRoot, nameOrSlug) {
    if (typeof nameOrSlug !== "string" || nameOrSlug.trim() === "") {
        throw new Error("A game Name or slug is required");
    }
    const slug = /^[A-Z]/.test(nameOrSlug) ? toSlug(nameOrSlug) : nameOrSlug;
    const manifestPath = path.join(repoRoot, "src", "games", slug, "shared", "Game.lua");
    if (!existsSync(manifestPath)) {
        throw new Error(`Manifest not found at src/games/${slug}/shared/Game.lua`);
    }

    const source = readFileSync(manifestPath, "utf8");
    const nameMatch = source.match(/Name\s*=\s*"([^"]+)"/);
    const name = nameMatch ? nameMatch[1] : nameOrSlug;
    const capsBlock = source.match(/Capabilities\s*=\s*\{([\s\S]*?)\n\s*\}/);
    const capabilities = capsBlock
        ? [...capsBlock[1].matchAll(/"([A-Za-z0-9_]+)"/g)].map((m) => m[1])
        : [];
    if (capabilities.length === 0) {
        throw new Error(`Could not read any capability from src/games/${slug}/shared/Game.lua`);
    }

    return { slug, name, capabilities, manifestPath, source };
}

export function inspectGame(repoRoot, nameOrSlug) {
    const { slug, name, capabilities, manifestPath, source } = readGameManifest(repoRoot, nameOrSlug);
    const gameDir = path.join(repoRoot, "src", "games", slug);
    const projectPath = path.join(repoRoot, "projects", `${slug}.project.json`);
    const publishPath = path.join(repoRoot, "projects", `${slug}.publish.json`);

    const realms = ["shared", "server", "client"].filter((r) => existsSync(path.join(gameDir, r)));
    const hasProject = existsSync(projectPath);
    const hasPublish = existsSync(publishPath);
    let publish = null;
    if (hasPublish) {
        try {
            publish = JSON.parse(readFileSync(publishPath, "utf8"));
        } catch {
            publish = null;
        }
    }

    return {
        name,
        slug,
        capabilities,
        realms,
        hasProject,
        hasPublish,
        publish,
        manifestPath: relPath(repoRoot, manifestPath),
        projectPath: hasProject ? relPath(repoRoot, projectPath) : null,
        publishPath: hasPublish ? relPath(repoRoot, publishPath) : null,
        manifest: source,
    };
}

export function refreshProject(repoRoot, nameOrSlug) {
    const { slug, name, capabilities } = readGameManifest(repoRoot, nameOrSlug);

    const projectPath = path.join(repoRoot, "projects", `${slug}.project.json`);
    const rojoProject = buildRojoProject(repoRoot, name, slug, capabilities);
    writeLf(projectPath, JSON.stringify(rojoProject, null, 2));

    return {
        name,
        slug,
        capabilities,
        projectFile: relPath(repoRoot, projectPath),
    };
}
