import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { existsSync, rmSync } from "node:fs";
import path from "node:path";
import { test } from "node:test";
import { handleRequest } from "../../mcp/server.mjs";

const REPO_ROOT = process.cwd();

function toolResult(name, args = {}) {
    const res = handleRequest(
        {
            jsonrpc: "2.0",
            id: 1,
            method: "tools/call",
            params: { name, arguments: args },
        },
        REPO_ROOT
    );
    assert.equal(res.error, undefined, `unexpected RPC error for ${name}`);
    const payload = JSON.parse(res.result.content[0].text);
    return { isError: Boolean(res.result.isError), payload };
}

function findTool(name) {
    const found = spawnSync(process.platform === "win32" ? "where" : "which", [name], { encoding: "utf8" });
    return (found.stdout ?? "").split(/\r?\n/).map((l) => l.trim()).find(Boolean);
}

test("list_capabilities and get_capability_details expose the live framework", () => {
    const { isError, payload } = toolResult("list_capabilities");
    assert.equal(isError, false);
    const ids = payload.capabilities.map((c) => c.id);
    assert.ok(ids.length >= 18, "discovers all framework capabilities");
    assert.ok(ids.includes("Economy") && ids.includes("Rebirth") && ids.includes("Ui"));

    const details = toolResult("get_capability_details", { id: "Economy" });
    assert.equal(details.isError, false);
    assert.ok(details.payload.sharedModules.includes("Ledger"));
    assert.match(details.payload.descriptor, /Id = "Economy"/);
});

test("list_presets and list_games return blueprints and existing games", () => {
    const presets = toolResult("list_presets");
    assert.equal(presets.isError, false);
    const presetIds = presets.payload.presets.map((p) => p.id);
    assert.deepEqual(presetIds, [
        "simulator",
        "endless-collectathon",
        "timed-rounds",
        "roguelike-arena",
        "tycoon",
        "obby",
        "pvp-arena",
        "tower-defense",
        "survival-horror",
        "party-minigames",
        "sandbox-rp",
        "minimal",
    ]);

    const games = toolResult("list_games");
    assert.equal(games.isError, false);
    const slugs = games.payload.games.map((g) => g.slug);
    assert.ok(slugs.includes("orb-rush") && slugs.includes("coin-rush") && slugs.includes("collect-an-orb"));

    const simulator = presets.payload.presets.find((p) => p.id === "simulator");
    assert.ok(simulator.capabilities.includes("PlaytimeRewards"));
    assert.ok(simulator.capabilities.includes("SpinWheel"));
    assert.ok(simulator.capabilities.includes("Boosts"));
    assert.ok(simulator.capabilities.includes("Mounts"));

    const roguelike = presets.payload.presets.find((p) => p.id === "roguelike-arena");
    assert.ok(roguelike.capabilities.includes("RunLoop"));
    assert.ok(roguelike.capabilities.includes("Quests"));
    assert.ok(roguelike.capabilities.includes("Codes"));
    assert.ok(roguelike.capabilities.includes("Vfx"));
    assert.ok(roguelike.capabilities.includes("AssetKit"));
    assert.ok(roguelike.capabilities.includes("Abilities"));
    assert.ok(roguelike.capabilities.includes("BossBar"));
    assert.ok(roguelike.capabilities.includes("Npc"));
    assert.ok(roguelike.capabilities.includes("Tutorial"));
    assert.ok(roguelike.capabilities.includes("Settings"));
    assert.ok(roguelike.capabilities.includes("Achievements"));
    assert.ok(roguelike.capabilities.includes("PlaytimeRewards"));
    assert.ok(roguelike.capabilities.includes("SpinWheel"));
    assert.ok(roguelike.capabilities.includes("Clans"));
    assert.ok(roguelike.capabilities.includes("LootTable"));
    assert.ok(roguelike.capabilities.includes("Weather"));

    const tycoon = presets.payload.presets.find((p) => p.id === "tycoon");
    assert.ok(tycoon.capabilities.includes("Tycoon"));
    assert.ok(tycoon.capabilities.includes("Pets"));
    assert.ok(tycoon.capabilities.includes("Zones"));
    assert.ok(tycoon.capabilities.includes("Codes"));
    assert.ok(tycoon.capabilities.includes("Gacha"));
    assert.ok(tycoon.capabilities.includes("AssetKit"));
    assert.ok(tycoon.capabilities.includes("ActionCamera"));
    assert.ok(tycoon.capabilities.includes("Npc"));
    assert.ok(tycoon.capabilities.includes("Tutorial"));
    assert.ok(tycoon.capabilities.includes("Settings"));
    assert.ok(tycoon.capabilities.includes("Achievements"));
    assert.ok(tycoon.capabilities.includes("PlaytimeRewards"));
    assert.ok(tycoon.capabilities.includes("SpinWheel"));
    assert.ok(tycoon.capabilities.includes("Boosts"));
    assert.ok(tycoon.capabilities.includes("Mounts"));

    const obby = presets.payload.presets.find((p) => p.id === "obby");
    assert.ok(obby.capabilities.includes("Obby"));
    assert.ok(obby.capabilities.includes("Codes"));
    assert.ok(obby.capabilities.includes("Pets"));
    assert.ok(obby.capabilities.includes("Settings"));
    assert.ok(obby.capabilities.includes("Achievements"));

    const pvp = presets.payload.presets.find((p) => p.id === "pvp-arena");
    assert.ok(pvp.capabilities.includes("Combat"));
    assert.ok(pvp.capabilities.includes("Lobby"));
    assert.ok(pvp.capabilities.includes("Abilities"));
    assert.ok(pvp.capabilities.includes("ActionCamera"));
    assert.ok(pvp.capabilities.includes("Settings"));
    assert.ok(pvp.capabilities.includes("Achievements"));
    assert.ok(pvp.capabilities.includes("Matchmaking"));
    assert.ok(pvp.capabilities.includes("Clans"));
    assert.ok(pvp.capabilities.includes("LootTable"));

    const towerDefense = presets.payload.presets.find((p) => p.id === "tower-defense");
    assert.ok(towerDefense.capabilities.includes("TowerDefense"));
    assert.ok(towerDefense.capabilities.includes("PlaytimeRewards"));
    assert.ok(towerDefense.capabilities.includes("SpinWheel"));
    assert.ok(towerDefense.capabilities.includes("SeasonPass"));
    assert.ok(towerDefense.capabilities.includes("DayEvents"));
    assert.ok(towerDefense.capabilities.includes("VipChat"));
    assert.ok(towerDefense.capabilities.includes("ActionCamera"));
    assert.ok(towerDefense.capabilities.includes("Environment"));
    assert.ok(towerDefense.capabilities.includes("Worldgen"));

    const survivalHorror = presets.payload.presets.find((p) => p.id === "survival-horror");
    assert.ok(survivalHorror.capabilities.includes("ResourceMeter"));
    assert.ok(survivalHorror.capabilities.includes("Enemies"));
    assert.ok(survivalHorror.capabilities.includes("Combat"));
    assert.ok(survivalHorror.capabilities.includes("Abilities"));
    assert.ok(survivalHorror.capabilities.includes("Boosts"));
    assert.ok(survivalHorror.capabilities.includes("ActionCamera"));
    assert.ok(survivalHorror.capabilities.includes("Environment"));
    assert.ok(survivalHorror.capabilities.includes("Worldgen"));
    assert.ok(survivalHorror.capabilities.includes("Weather"));

    const partyMinigames = presets.payload.presets.find((p) => p.id === "party-minigames");
    assert.ok(partyMinigames.capabilities.includes("Minigames"));
    assert.ok(partyMinigames.capabilities.includes("LootTable"));
    assert.ok(partyMinigames.capabilities.includes("Checkpoints"));
    assert.ok(partyMinigames.capabilities.includes("Clans"));
    assert.ok(partyMinigames.capabilities.includes("Boosts"));
    assert.ok(partyMinigames.capabilities.includes("Mounts"));
    assert.ok(partyMinigames.capabilities.includes("SpinWheel"));
    assert.ok(partyMinigames.capabilities.includes("PlaytimeRewards"));
    assert.ok(partyMinigames.capabilities.includes("SeasonPass"));
    assert.ok(partyMinigames.capabilities.includes("DayEvents"));
    assert.ok(partyMinigames.capabilities.includes("VipChat"));
    assert.ok(partyMinigames.capabilities.includes("ActionCamera"));
    assert.ok(partyMinigames.capabilities.includes("Environment"));
    assert.ok(partyMinigames.capabilities.includes("Worldgen"));
    assert.ok(partyMinigames.capabilities.includes("Emotes"));

    const sandboxRp = presets.payload.presets.find((p) => p.id === "sandbox-rp");
    assert.ok(sandboxRp.capabilities.includes("Plots"));
    assert.ok(sandboxRp.capabilities.includes("Dialogue"));
    assert.ok(sandboxRp.capabilities.includes("Weather"));
    assert.ok(sandboxRp.capabilities.includes("Emotes"));
    assert.ok(sandboxRp.capabilities.includes("Mounts"));
    assert.ok(sandboxRp.capabilities.includes("Pets"));
    assert.ok(sandboxRp.capabilities.includes("Clans"));
    assert.ok(sandboxRp.capabilities.includes("Trading"));
    assert.ok(sandboxRp.capabilities.includes("Boosts"));
    assert.ok(sandboxRp.capabilities.includes("SpinWheel"));
    assert.ok(sandboxRp.capabilities.includes("PlaytimeRewards"));
    assert.ok(sandboxRp.capabilities.includes("SeasonPass"));
    assert.ok(sandboxRp.capabilities.includes("DayEvents"));
    assert.ok(sandboxRp.capabilities.includes("VipChat"));
    assert.ok(sandboxRp.capabilities.includes("ActionCamera"));
    assert.ok(sandboxRp.capabilities.includes("Environment"));
    assert.ok(sandboxRp.capabilities.includes("Worldgen"));
});

test("recommend_blueprint maps game ideas to presets and capabilities", () => {
    const rec = toolResult("recommend_blueprint", { idea: "first-person survival horror dungeon" });
    assert.equal(rec.isError, false);
    assert.equal(typeof rec.payload.preset, "string");
    assert.ok(rec.payload.preset.length > 0);
});

test("list_themes returns all 4 themes with Font and Style", () => {
    const { isError, payload } = toolResult("list_themes");
    assert.equal(isError, false);
    const byId = new Map(payload.themes.map((t) => [t.id, t]));
    assert.deepEqual([...byId.keys()], ["dark-dungeon", "candy-pop", "cyber-neon", "sunset-adventure"]);
    assert.equal(byId.get("dark-dungeon").ui.Font, "Merriweather");
    assert.equal(byId.get("dark-dungeon").ui.Style, "Ornate");
    assert.equal(byId.get("candy-pop").ui.Font, "FredokaOne");
    assert.equal(byId.get("candy-pop").ui.Style, "Chunky");
    assert.equal(byId.get("cyber-neon").ui.Font, "Michroma");
    assert.equal(byId.get("cyber-neon").ui.Style, "Cyber");
    assert.equal(byId.get("sunset-adventure").ui.Font, "GothamBold");
    assert.equal(byId.get("sunset-adventure").ui.Style, "Sleek");
});

test("list_assets returns curated verified audio IDs and supports filtering", () => {
    const all = toolResult("list_assets");
    assert.equal(all.isError, false);
    assert.deepEqual(all.payload.categories, ["ambient", "combat", "ui", "collect"]);
    const soundIds = new Set(all.payload.assets.map((a) => a.soundId));
    for (const expected of [
        "rbxassetid://137658646948907",
        "rbxassetid://9113161406",
        "rbxassetid://93529351909119",
        "rbxassetid://83107417896713",
        "rbxassetid://2415965014",
        "rbxassetid://119370493144159",
        "rbxassetid://86604842687155",
    ]) {
        assert.ok(soundIds.has(expected), `missing curated audio ${expected}`);
    }

    const combat = toolResult("list_assets", { category: "combat" });
    assert.equal(combat.isError, false);
    assert.ok(combat.payload.assets.length >= 2);
    assert.ok(combat.payload.assets.every((a) => a.category === "combat"));

    const ui = toolResult("list_assets", { category: "ui" });
    assert.equal(ui.isError, false);
    assert.ok(ui.payload.assets.some((a) => a.soundId === "rbxassetid://2415965014"));

    const dungeon = toolResult("list_assets", { query: "dungeon" });
    assert.equal(dungeon.isError, false);
    assert.ok(dungeon.payload.assets.some((a) => a.soundId === "rbxassetid://83107417896713"));

    const models = toolResult("list_assets", { type: "model" });
    assert.equal(models.isError, false);
    assert.equal(models.payload.assets.length, 9);
    assert.ok(models.payload.assets.every((a) => a.type === "model"));
    const modelIds = new Set(models.payload.assets.map((a) => a.id));
    for (const id of [
        "8074049556",
        "666737805",
        "13455620376",
        "74092040814822",
        "84668467276129",
        "98888830458193",
        "15177875883",
        "74559523986890",
        "102897928423678",
    ]) {
        assert.ok(modelIds.has(id), `missing curated model ${id}`);
    }

    const dungeonModels = toolResult("list_assets", { type: "model", category: "dungeon" });
    assert.equal(dungeonModels.isError, false);
    assert.equal(dungeonModels.payload.assets.length, 3);
    assert.ok(dungeonModels.payload.assets.every((a) => a.type === "model" && a.category === "dungeon"));
});

test("list_external_kits returns curated CC0 kits and supports filtering", () => {
    const res = toolResult("list_external_kits");
    assert.equal(res.isError, false);
    assert.ok(Array.isArray(res.payload.kits) && res.payload.kits.length >= 1);
    assert.deepEqual(res.payload.categories, ["environment", "characters", "props", "ui", "textures"]);

    const kenney = toolResult("list_external_kits", { creator: "Kenney" });
    assert.equal(kenney.isError, false);
    assert.ok(kenney.payload.kits.length >= 1);
    assert.ok(kenney.payload.kits.every((k) => k.creator.includes("Kenney")));
});

test("inspect_game reads an existing game manifest and errors on missing games", () => {
    const bySlug = toolResult("inspect_game", { game: "orb-rush" });
    assert.equal(bySlug.isError, false);
    assert.equal(bySlug.payload.name, "OrbRush");
    assert.equal(bySlug.payload.slug, "orb-rush");
    assert.ok(bySlug.payload.capabilities.includes("Economy"));
    assert.ok(bySlug.payload.realms.includes("shared"));
    assert.equal(bySlug.payload.hasProject, true);
    assert.equal(bySlug.payload.hasPublish, true);
    assert.match(bySlug.payload.manifest, /Name = "OrbRush"/);

    const byName = toolResult("inspect_game", { game: "OrbRush" });
    assert.equal(byName.isError, false);
    assert.equal(byName.payload.slug, "orb-rush");

    const missing = handleRequest(
        {
            jsonrpc: "2.0",
            id: 2,
            method: "tools/call",
            params: { name: "inspect_game", arguments: { game: "does-not-exist" } },
        },
        REPO_ROOT
    );
    assert.equal(missing.result.isError, true);
});

test("scaffold_capability generates plug-and-play Luau that passes lint, format, and headless test", () => {
    const capDir = path.join(REPO_ROOT, "src", "framework", "capabilities", "ZzTestCap");
    const specFile = path.join(REPO_ROOT, "tests", "capabilities", "ZzTestCapRules.spec.luau");
    rmSync(capDir, { recursive: true, force: true });
    rmSync(specFile, { force: true });

    try {
        const res = toolResult("scaffold_capability", {
            id: "ZzTestCap",
            description: "Temporary test capability.",
            depends: ["Economy"],
            realms: ["shared", "server", "client"],
            pureModule: "Rules",
        });
        assert.equal(res.isError, false);
        assert.ok(existsSync(path.join(capDir, "shared", "init.lua")));
        assert.ok(existsSync(path.join(capDir, "shared", "Rules.lua")));
        assert.ok(existsSync(path.join(capDir, "server", "init.lua")));
        assert.ok(existsSync(path.join(capDir, "client", "init.lua")));
        assert.ok(existsSync(specFile));

        if (findTool("stylua")) {
            const st = spawnSync("stylua", ["--check", capDir, specFile], { encoding: "utf8" });
            assert.equal(st.status, 0, `stylua failed:\n${st.stdout}\n${st.stderr}`);
        }
        if (findTool("selene")) {
            const se = spawnSync("selene", [capDir], { encoding: "utf8" });
            assert.equal(se.status, 0, `selene failed:\n${se.stdout}\n${se.stderr}`);
        }
        if (findTool("luau-analyze")) {
            const la = spawnSync("luau-analyze", [path.join(capDir, "shared")], { encoding: "utf8" });
            assert.equal(la.status, 0, `luau-analyze failed:\n${la.stdout}\n${la.stderr}`);
        }
        if (findTool("luau")) {
            const lu = spawnSync("luau", [specFile], { encoding: "utf8" });
            assert.equal(lu.status, 0, `luau spec failed:\n${lu.stdout}\n${lu.stderr}`);
        }
    } finally {
        rmSync(capDir, { recursive: true, force: true });
        rmSync(specFile, { force: true });
    }
});

test("create_game auto-resolves dependencies, builds with Rojo, and refresh_project is idempotent", () => {
    const gameDir = path.join(REPO_ROOT, "src", "games", "zz-mcp-test");
    const projFile = path.join(REPO_ROOT, "projects", "zz-mcp-test.project.json");
    const pubFile = path.join(REPO_ROOT, "projects", "zz-mcp-test.publish.json");
    const builtFile = path.join(REPO_ROOT, "build", "zz-mcp-test.mcp.rbxlx");
    rmSync(gameDir, { recursive: true, force: true });
    rmSync(projFile, { force: true });
    rmSync(pubFile, { force: true });
    rmSync(builtFile, { force: true });

    try {
        // Request only Shop + Ui: Persistence and Economy must be added transitively.
        // Also pass cameraMode: "Isometric" to verify ActionCamera is added and Mode is set.
        const created = toolResult("create_game", {
            name: "ZzMcpTest",
            preset: "minimal",
            capabilities: ["Shop", "Ui"],
            cameraMode: "Isometric",
        });
        assert.equal(created.isError, false);
        assert.ok(created.payload.capabilities.includes("Persistence"));
        assert.ok(created.payload.capabilities.includes("Economy"));
        assert.ok(created.payload.capabilities.includes("Shop"));
        assert.ok(created.payload.capabilities.includes("ActionCamera"));
        assert.ok(existsSync(projFile) && existsSync(pubFile));
        const inspected = toolResult("inspect_game", { game: "ZzMcpTest" });
        assert.equal(inspected.isError, false);
        assert.match(inspected.payload.manifest, /Mode = "Isometric"/);

        if (findTool("stylua")) {
            const st = spawnSync("stylua", ["--check", gameDir], { encoding: "utf8" });
            assert.equal(st.status, 0, `stylua failed:\n${st.stdout}\n${st.stderr}`);
        }
        if (findTool("rojo")) {
            const rj = spawnSync("rojo", ["build", projFile, "-o", builtFile], { encoding: "utf8" });
            assert.equal(rj.status, 0, `rojo build failed:\n${rj.stdout}\n${rj.stderr}`);
        }

        const refreshed = toolResult("refresh_project", { game: "ZzMcpTest" });
        assert.equal(refreshed.isError, false);
        assert.equal(refreshed.payload.slug, "zz-mcp-test");
    } finally {
        rmSync(gameDir, { recursive: true, force: true });
        rmSync(projFile, { force: true });
        rmSync(pubFile, { force: true });
        rmSync(builtFile, { force: true });
    }
});

test("stdio MCP server handles initialize, tools/list, prompts/get, and tools/call", () => {
    const requests = [
        { jsonrpc: "2.0", id: 1, method: "initialize", params: { protocolVersion: "2024-11-05" } },
        { jsonrpc: "2.0", method: "notifications/initialized" },
        { jsonrpc: "2.0", id: 2, method: "tools/list" },
        { jsonrpc: "2.0", id: 3, method: "prompts/get", params: { name: "build_game_from_idea", arguments: { idea: "Archero 2" } } },
        { jsonrpc: "2.0", id: 4, method: "tools/call", params: { name: "list_presets", arguments: {} } },
    ]
        .map((r) => JSON.stringify(r))
        .join("\n");

    const proc = spawnSync("node", ["mcp/server.mjs"], {
        cwd: REPO_ROOT,
        input: `${requests}\n`,
        encoding: "utf8",
    });
    assert.equal(proc.status, 0, `MCP server exited with ${proc.status}: ${proc.stderr}`);

    const replies = proc.stdout.trim().split(/\r?\n/).map((line) => JSON.parse(line));
    assert.equal(replies.length, 4, "notification produces no reply; 4 requests produce 4 replies");
    assert.equal(replies[0].result.serverInfo.name, "roblox-gamefactory");
    assert.ok(replies[1].result.tools.some((t) => t.name === "scaffold_capability"));
    assert.ok(replies[1].result.tools.some((t) => t.name === "recommend_blueprint"));
    assert.equal(replies[1].result.tools.length, 14);
    assert.match(replies[2].result.messages[0].content.text, /Archero 2/);
    assert.equal(replies[3].result.isError, undefined);
});
