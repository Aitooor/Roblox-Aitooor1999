// Discovers existing games and their project/publish metadata in the repository.

import { existsSync, readdirSync, readFileSync } from "node:fs";
import path from "node:path";
import { parseGameManifest } from "./registry-parse.mjs";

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
            const manifest = parseGameManifest(source, slug);
            return {
                ...manifest,
                hasProject: existsSync(path.join(repoRoot, "projects", `${slug}.project.json`)),
                hasPublish: existsSync(path.join(repoRoot, "projects", `${slug}.publish.json`)),
            };
        })
        .filter(Boolean);
}
