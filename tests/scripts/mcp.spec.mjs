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
        "minimal",
    ]);

    const games = toolResult("list_games");
    assert.equal(games.isError, false);
    const slugs = games.payload.games.map((g) => g.slug);
    assert.ok(slugs.includes("orb-rush") && slugs.includes("coin-rush") && slugs.includes("collect-an-orb"));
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
        const created = toolResult("create_game", {
            name: "ZzMcpTest",
            preset: "minimal",
            capabilities: ["Shop", "Ui"],
        });
        assert.equal(created.isError, false);
        assert.ok(created.payload.capabilities.includes("Persistence"));
        assert.ok(created.payload.capabilities.includes("Economy"));
        assert.ok(created.payload.capabilities.includes("Shop"));
        assert.ok(existsSync(projFile) && existsSync(pubFile));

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
    assert.match(replies[2].result.messages[0].content.text, /Archero 2/);
    assert.equal(replies[3].result.isError, undefined);
});
