// Cross-platform generators for games, Rojo projects, and plug-and-play capabilities.
// Everything emitted here uses LF line endings and matches StyLua/Selene conventions.

import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import { PRESETS, THEMES } from "./presets.mjs";
import { listCapabilities, resolveDependencies } from "./registry.mjs";

export function assertPascalCase(name, label = "Name") {
    if (typeof name !== "string" || !/^[A-Z][A-Za-z0-9]*$/.test(name)) {
        throw new Error(`${label} must be PascalCase letters and digits only (e.g. OrbRush), got '${name}'`);
    }
}

export function toSlug(pascalName) {
    assertPascalCase(pascalName, "Game name");
    return pascalName
        .replace(/([a-z0-9])([A-Z])/g, "$1-$2")
        .toLowerCase();
}

export function toTitle(pascalName) {
    return pascalName.replace(/([a-z0-9])([A-Z])/g, "$1 $2");
}

function isPlainObject(v) {
    return v !== null && typeof v === "object" && !Array.isArray(v);
}

function isIdentifier(key) {
    return /^[A-Za-z_][A-Za-z0-9_]*$/.test(key);
}

function formatKey(key) {
    if (/^\d+$/.test(key)) {
        return `[${key}]`;
    }
    if (isIdentifier(key)) {
        return key;
    }
    return `[${JSON.stringify(key)}]`;
}

export function luaSerialize(value, indent = 0) {
    if (value === null || value === undefined) {
        return "nil";
    }
    if (typeof value === "boolean" || typeof value === "number") {
        return String(value);
    }
    if (typeof value === "string") {
        return JSON.stringify(value);
    }
    const pad = "    ".repeat(indent);
    const childPad = "    ".repeat(indent + 1);
    if (Array.isArray(value)) {
        if (value.length === 0) {
            return "{}";
        }
        const primitivesOnly = value.every((v) => !Array.isArray(v) && !isPlainObject(v));
        if (primitivesOnly && value.length <= 6) {
            const inline = `{ ${value.map((v) => luaSerialize(v, 0)).join(", ")} }`;
            if (inline.length <= 90) {
                return inline;
            }
        }
        const lines = value.map((v) => `${childPad}${luaSerialize(v, indent + 1)},`);
        return `{\n${lines.join("\n")}\n${pad}}`;
    }
    if (isPlainObject(value)) {
        const entries = Object.entries(value);
        if (entries.length === 0) {
            return "{}";
        }
        const allPrimitive = entries.every(([, v]) => !Array.isArray(v) && !isPlainObject(v));
        if (allPrimitive && entries.length <= 4) {
            const inline = `{ ${entries.map(([k, v]) => `${formatKey(k)} = ${luaSerialize(v, 0)}`).join(", ")} }`;
            if (inline.length <= 95) {
                return inline;
            }
        }
        const lines = entries.map(([k, v]) => `${childPad}${formatKey(k)} = ${luaSerialize(v, indent + 1)},`);
        return `{\n${lines.join("\n")}\n${pad}}`;
    }
    throw new Error(`Unsupported value type for Luau serialization: ${typeof value}`);
}

function buildRojoProject(repoRoot, name, slug, capabilities) {
    const realmCaps = (realm) => {
        const out = {};
        for (const cap of capabilities) {
            if (existsSync(path.join(repoRoot, "src", "framework", "capabilities", cap, realm))) {
                out[cap] = { $path: `../src/framework/capabilities/${cap}/${realm}` };
            }
        }
        return out;
    };

    return {
        name,
        tree: {
            $className: "DataModel",
            Lighting: {
                $className: "Lighting",
                $properties: {
                    Technology: "ShadowMap",
                },
            },
            ReplicatedStorage: {
                $className: "ReplicatedStorage",
                Framework: {
                    $className: "Folder",
                    Core: { $path: "../src/framework/core" },
                    Platform: { $path: "../src/framework/platform/shared" },
                    Capability: {
                        $className: "Folder",
                        ...realmCaps("shared"),
                    },
                },
                Games: {
                    $className: "Folder",
                    [name]: { $path: `../src/games/${slug}/shared` },
                },
            },
            ServerScriptService: {
                $className: "ServerScriptService",
                Framework: {
                    $className: "Folder",
                    Platform: { $path: "../src/framework/platform/server" },
                    Capability: {
                        $className: "Folder",
                        ...realmCaps("server"),
                    },
                },
                Games: {
                    $className: "Folder",
                    [name]: { $path: `../src/games/${slug}/server` },
                },
            },
            StarterPlayer: {
                StarterPlayerScripts: {
                    $className: "StarterPlayerScripts",
                    Framework: {
                        $className: "Folder",
                        Platform: { $path: "../src/framework/platform/client" },
                        Capability: {
                            $className: "Folder",
                            ...realmCaps("client"),
                        },
                    },
                    Games: {
                        $className: "Folder",
                        [name]: { $path: `../src/games/${slug}/client` },
                    },
                },
            },
        },
    };
}

function writeLf(filePath, content) {
    mkdirSync(path.dirname(filePath), { recursive: true });
    const normalized = content.replace(/\r\n/g, "\n");
    writeFileSync(filePath, normalized.endsWith("\n") ? normalized : `${normalized}\n`, "utf8");
}

function deepMerge(base, extra) {
    if (!isPlainObject(base) || !isPlainObject(extra)) {
        return extra;
    }
    const out = { ...base };
    for (const [k, v] of Object.entries(extra)) {
        out[k] = isPlainObject(v) && isPlainObject(out[k]) ? deepMerge(out[k], v) : v;
    }
    return out;
}

export const CAMERA_MODES = [
    "TopDown",
    "Isometric",
    "ThirdPerson",
    "OverShoulder",
    "ThirdPersonWide",
    "FirstPerson",
    "FirstPersonBob",
];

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
    const accent = Array.isArray(params?.accent) && params.accent.length === 3 ? params.accent : [100, 210, 255];
    const helpLines = Array.isArray(params?.helpLines) && params.helpLines.length > 0
        ? params.helpLines
        : [
            "Explore the arena and collect pickups to earn coins.",
            "Spend coins in the shop to upgrade your stats.",
            "Climb the leaderboard and unlock milestones.",
        ];

    const baseConfig = preset.defaultConfig({ name, title, accent, helpLines });
    const themeId = params?.theme ?? preset.defaultTheme;
    if (themeId) {
        const theme = THEMES[themeId];
        if (!theme) {
            throw new Error(`Unknown theme '${themeId}'. Available: ${Object.keys(THEMES).join(", ")}`);
        }
        baseConfig.Ui = { ...(baseConfig.Ui ?? {}), ...theme.ui };
        if (params?.accent) {
            baseConfig.Ui.Accent = params.accent;
        }
        if (baseConfig.Environment) {
            baseConfig.Environment.Day = { ...theme.day };
        }
    }
    const config = params?.config ? deepMerge(baseConfig, params.config) : baseConfig;
    if (cameraMode) {
        config.ActionCamera = { ...(config.ActionCamera ?? {}), Mode: cameraMode };
    }

    const manifestSource = [
        "--!strict",
        `-- ${title}: generated via roblox-gamefactory using the '${presetId}' preset.`,
        "",
        "return {",
        `    Name = ${JSON.stringify(name)},`,
        `    Capabilities = ${luaSerialize(capabilities, 1)},`,
        `    Config = ${luaSerialize(config, 1)},`,
        "}",
    ].join("\n");

    const serverHost = [
        "--!strict",
        `-- ${name} server host: boots the framework with this game's manifest.`,
        "",
        'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
        'local ServerScriptService = game:GetService("ServerScriptService")',
        "",
        `local Game = require(ReplicatedStorage.Games.${name}.Game)`,
        'local Runner = require(ServerScriptService.Framework.Platform.Runner)',
        "",
        "Runner.startServer(Game)",
    ].join("\n");

    const clientHost = [
        "--!strict",
        `-- ${name} client host: boots the framework with this game's manifest.`,
        "",
        'local PlayersService = game:GetService("Players")',
        'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
        "",
        `local Game = require(ReplicatedStorage.Games.${name}.Game)`,
        'local Runner = require(PlayersService.LocalPlayer.PlayerScripts.Framework.Platform.Runner)',
        "",
        "Runner.startClient(Game)",
    ].join("\n");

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

    writeLf(files.manifest, manifestSource);
    writeLf(files.serverHost, serverHost);
    writeLf(files.clientHost, clientHost);
    writeLf(files.project, JSON.stringify(rojoProject, null, 2));
    writeLf(files.publish, JSON.stringify(publishConfig, null, 2));

    return {
        name,
        slug,
        preset: presetId,
        capabilities,
        filesCreated: Object.values(files).map((f) => path.relative(repoRoot, f).replace(/\\/g, "/")),
    };
}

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
        manifestPath: path.relative(repoRoot, manifestPath).replace(/\\/g, "/"),
        projectPath: hasProject ? path.relative(repoRoot, projectPath).replace(/\\/g, "/") : null,
        publishPath: hasPublish ? path.relative(repoRoot, publishPath).replace(/\\/g, "/") : null,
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
        projectFile: path.relative(repoRoot, projectPath).replace(/\\/g, "/"),
    };
}

export function scaffoldCapability(repoRoot, params) {
    const id = params?.id;
    assertPascalCase(id, "Capability Id");

    const description = typeof params?.description === "string" && params.description.trim()
        ? params.description.trim()
        : `${id} capability.`;
    const depends = Array.isArray(params?.depends) ? params.depends : [];
    const priority = Number.isInteger(params?.priority) ? params.priority : 0;
    const realms = Array.isArray(params?.realms) && params.realms.length > 0
        ? params.realms
        : ["shared", "server"];
    const pureModule = params?.pureModule ? String(params.pureModule) : undefined;
    if (pureModule) {
        assertPascalCase(pureModule, "pureModule");
    }

    const known = new Set(listCapabilities(repoRoot).map((c) => c.id));
    for (const dep of depends) {
        if (!known.has(dep)) {
            throw new Error(`Unknown dependency '${dep}' in Depends`);
        }
    }

    const capDir = path.join(repoRoot, "src", "framework", "capabilities", id);
    if (!params?.overwrite && existsSync(capDir)) {
        throw new Error(`Capability '${id}' already exists. Pass overwrite: true to replace it.`);
    }

    const filesCreated = [];

    const descriptor = [
        "--!strict",
        `-- ${id}'s descriptor: ${description}`,
        "",
        "return {",
        `    Id = ${JSON.stringify(id)},`,
        `    Depends = ${luaSerialize(depends, 1)},`,
        `    Priority = ${priority},`,
        "}",
    ].join("\n");
    const descriptorPath = path.join(capDir, "shared", "init.lua");
    writeLf(descriptorPath, descriptor);
    filesCreated.push(descriptorPath);

    if (pureModule) {
        const modPath = path.join(capDir, "shared", `${pureModule}.lua`);
        const modSource = [
            "--!strict",
            `-- Pure ${id}/${pureModule} rules: deterministic, Roblox-free, and unit-tested.`,
            "",
            `local ${pureModule} = {}`,
            "",
            `export type Config = {`,
            "    Enabled: boolean,",
            "}",
            "",
            `function ${pureModule}.resolve(raw: any): Config`,
            `    local section = if type(raw) == "table" then raw.${id} else nil`,
            `    if type(section) ~= "table" then`,
            "        return { Enabled = true }",
            "    end",
            "    return {",
            "        Enabled = if type(section.Enabled) == \"boolean\" then section.Enabled else true,",
            "    }",
            "end",
            "",
            `return ${pureModule}`,
        ].join("\n");
        writeLf(modPath, modSource);
        filesCreated.push(modPath);

        const specPath = path.join(repoRoot, "tests", "capabilities", `${id}${pureModule}.spec.luau`);
        const specSource = [
            "--!strict",
            `-- Run headless: luau tests/capabilities/${id}${pureModule}.spec.luau`,
            "",
            'local Assert = require("../../src/test/testkit/Assert")',
            `local ${pureModule} = require("../../src/framework/capabilities/${id}/shared/${pureModule}")`,
            "",
            `local defaults = ${pureModule}.resolve(nil)`,
            'Assert.isTrue(defaults.Enabled, "defaults to enabled")',
            "",
            `local disabled = ${pureModule}.resolve({ ${id} = { Enabled = false } })`,
            'Assert.isTrue(not disabled.Enabled, "respects explicit disable")',
            "",
            `print("${id}/${pureModule} tests passed")`,
        ].join("\n");
        writeLf(specPath, specSource);
        filesCreated.push(specPath);
    }

    if (realms.includes("server")) {
        const serverPath = path.join(capDir, "server", "init.lua");
        const requirePure = pureModule
            ? `\nlocal ${pureModule} = require(ReplicatedStorage.Framework.Capability.${id}.${pureModule})\n`
            : "\n";
        const resolveLine = pureModule
            ? `    local settings = ${pureModule}.resolve(ctx.Config)\n`
            : "";
        const serverSource = [
            "--!strict",
            `-- ${id} (server): authoritative server logic for ${id}.`,
            "",
            'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
            requirePure + 'local Signal = require(ReplicatedStorage.Framework.Core.Signal)',
            "",
            `local ${id} = { Id = ${JSON.stringify(id)} }`,
            "",
            `function ${id}.Init(ctx: any): any`,
            resolveLine + "    local changed = Signal.new()",
            "    local log = ctx.Logger",
            "    if log then",
            `        log:info("${id} initialized")`,
            "    end",
            "    return {",
            "        changed = changed,",
            ...(pureModule ? ["        settings = settings,"] : []),
            "    }",
            "end",
            "",
            "-- Read optional collaborators in Start, never in Init.",
            `function ${id}.Start(_ctx: any, _api: any) end`,
            "",
            `return ${id}`,
        ].join("\n");
        writeLf(serverPath, serverSource);
        filesCreated.push(serverPath);
    }

    if (realms.includes("client")) {
        const clientPath = path.join(capDir, "client", "init.lua");
        const clientSource = [
            "--!strict",
            `-- ${id} (client): presentation and input requests for ${id}.`,
            "",
            `local ${id} = { Id = ${JSON.stringify(id)} }`,
            "",
            `function ${id}.Init(_ctx: any): any`,
            "    return {}",
            "end",
            "",
            `function ${id}.Start(_ctx: any, _api: any) end`,
            "",
            `return ${id}`,
        ].join("\n");
        writeLf(clientPath, clientSource);
        filesCreated.push(clientPath);
    }

    return {
        id,
        depends,
        realms,
        pureModule: pureModule ?? null,
        filesCreated: filesCreated.map((f) => path.relative(repoRoot, f).replace(/\\/g, "/")),
    };
}
