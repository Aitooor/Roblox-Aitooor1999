// createGame: scaffolds a new game from a preset.

import { existsSync } from "node:fs";
import path from "node:path";
import { PRESETS } from "./presets.mjs";
import { resolveDependencies } from "./registry.mjs";
import { CAMERA_MODES, buildConfig } from "./generator-game-config.mjs";
import { clientHostSource, manifestSource, serverHostSource } from "./generator-game-sources.mjs";
import { buildRojoProject } from "./generator-rojo.mjs";
import { assertPascalCase, relPath, toSlug, toTitle, writeLf } from "./generator-util.mjs";

export { CAMERA_MODES };
export function createGame(repoRoot, params) {
    const name = params?.name;
    assertPascalCase(name, "Game name");
    const slug = toSlug(name);

    const presetId = params?.preset ?? "simulator";
    const preset = PRESETS[presetId];
    if (!preset) {
        throw new Error(`Unknown preset '${presetId}'. Available: ${Object.keys(PRESETS).join(", ")}`);
    }

    const cameraMode = params?.cameraMode;
    if (cameraMode !== undefined && !CAMERA_MODES.includes(cameraMode)) {
        throw new Error(`Unknown cameraMode '${cameraMode}'. Available: ${CAMERA_MODES.join(", ")}`);
    }

    const requested = Array.isArray(params?.capabilities) && params.capabilities.length > 0
        ? [...params.capabilities]
        : [...preset.capabilities];
    if (cameraMode && !requested.includes("ActionCamera")) {
        requested.push("ActionCamera");
    }
    const capabilities = resolveDependencies(repoRoot, requested);

    const gameDir = path.join(repoRoot, "src", "games", slug);
    const projectPath = path.join(repoRoot, "projects", `${slug}.project.json`);
    const publishPath = path.join(repoRoot, "projects", `${slug}.publish.json`);

    if (!params?.overwrite && (existsSync(gameDir) || existsSync(projectPath))) {
        throw new Error(`Game '${slug}' already exists. Pass overwrite: true to replace it.`);
    }

    const title = params?.title ?? toTitle(name);
    const config = buildConfig(params, preset, name, title);
    if (cameraMode) {
        config.ActionCamera = { ...(config.ActionCamera ?? {}), Mode: cameraMode };
    }

    const rojoProject = buildRojoProject(repoRoot, name, slug, capabilities);
    const publishConfig = {
        name: title,
        description: params?.description ?? `${title} — built with the Roblox GameFramework.`,
        placeId: Number.isInteger(params?.placeId) ? params.placeId : 0,
    };

    const files = {
        manifest: path.join(gameDir, "shared", "Game.lua"),
        serverHost: path.join(gameDir, "server", "Bootstrap.server.lua"),
        clientHost: path.join(gameDir, "client", "Bootstrap.client.lua"),
        project: projectPath,
        publish: publishPath,
    };

    writeLf(files.manifest, manifestSource(title, presetId, name, capabilities, config));
    writeLf(files.serverHost, serverHostSource(name));
    writeLf(files.clientHost, clientHostSource(name));
    writeLf(files.project, JSON.stringify(rojoProject, null, 2));
    writeLf(files.publish, JSON.stringify(publishConfig, null, 2));

    return {
        name,
        slug,
        preset: presetId,
        capabilities,
        filesCreated: Object.values(files).map((f) => relPath(repoRoot, f)),
    };
}
