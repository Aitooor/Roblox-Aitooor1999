// Permanent API contract checks across all framework capabilities:
// 1. Server modules must not call nonexistent economy.grant(, economy.spend(, or progress.increment(
//    (real APIs are economy.add and progress.add).
// 2. Client modules must not pass an Action string literal to ui.render rows outside
//    Menu.ACTIONS ("buy", "claim", "none").

import assert from "node:assert/strict";
import { existsSync, readdirSync, readFileSync } from "node:fs";
import path from "node:path";
import { test } from "node:test";

const CAPABILITIES_DIR = "src/framework/capabilities";
const VALID_MENU_ACTIONS = new Set(["buy", "claim", "none"]);
const FORBIDDEN_SERVER_CALLS = /\b(economy\.grant|economy\.spend|progress\.increment)\s*\(/g;
const ACTION_LITERAL = /\bAction\s*=\s*["']([^"']*)["']/g;

function stripLineComment(line) {
    // Strip Lua single-line comments outside simple string literals.
    let inQuote = null;
    for (let i = 0; i < line.length; i += 1) {
        const ch = line[i];
        if (inQuote) {
            if (ch === "\\" && i + 1 < line.length) {
                i += 1;
            } else if (ch === inQuote) {
                inQuote = null;
            }
        } else if (ch === '"' || ch === "'") {
            inQuote = ch;
        } else if (ch === "-" && line[i + 1] === "-") {
            return line.slice(0, i);
        }
    }
    return line;
}

export function findForbiddenServerCalls(source) {
    const violations = [];
    const lines = source.split(/\r?\n/);
    for (const [index, rawLine] of lines.entries()) {
        const line = stripLineComment(rawLine);
        FORBIDDEN_SERVER_CALLS.lastIndex = 0;
        let match;
        while ((match = FORBIDDEN_SERVER_CALLS.exec(line)) !== null) {
            violations.push({ line: index + 1, call: match[1] });
        }
    }
    return violations;
}

export function findInvalidClientActions(source) {
    const violations = [];
    const lines = source.split(/\r?\n/);
    for (const [index, rawLine] of lines.entries()) {
        const line = stripLineComment(rawLine);
        ACTION_LITERAL.lastIndex = 0;
        let match;
        while ((match = ACTION_LITERAL.exec(line)) !== null) {
            const action = match[1];
            if (!VALID_MENU_ACTIONS.has(action)) {
                violations.push({ line: index + 1, action });
            }
        }
    }
    return violations;
}

function collectRealmLuaFiles(realm) {
    if (!existsSync(CAPABILITIES_DIR)) {
        return [];
    }
    const files = [];
    const caps = readdirSync(CAPABILITIES_DIR, { withFileTypes: true })
        .filter((d) => d.isDirectory())
        .sort((a, b) => a.name.localeCompare(b.name));

    for (const cap of caps) {
        const realmDir = path.join(CAPABILITIES_DIR, cap.name, realm);
        if (!existsSync(realmDir)) {
            continue;
        }
        const entries = readdirSync(realmDir, { withFileTypes: true })
            .filter((d) => d.isFile() && d.name.endsWith(".lua"))
            .sort((a, b) => a.name.localeCompare(b.name));
        for (const entry of entries) {
            files.push(path.join(realmDir, entry.name).replace(/\\/g, "/"));
        }
    }
    return files;
}

test("server capabilities do not call nonexistent economy.grant, economy.spend, or progress.increment", () => {
    const serverFiles = collectRealmLuaFiles("server");
    assert.ok(serverFiles.length > 0, "expected at least one server capability file");

    const allViolations = [];
    for (const file of serverFiles) {
        const source = readFileSync(file, "utf8");
        for (const v of findForbiddenServerCalls(source)) {
            allViolations.push(`${file}:${v.line} calls ${v.call}(`);
        }
    }

    assert.deepEqual(allViolations, [], `Forbidden server API calls found:\n${allViolations.join("\n")}`);
});

test("client capabilities only use Menu.ACTIONS literals (buy, claim, none) for Action", () => {
    const clientFiles = collectRealmLuaFiles("client");
    assert.ok(clientFiles.length > 0, "expected at least one client capability file");

    const allViolations = [];
    for (const file of clientFiles) {
        const source = readFileSync(file, "utf8");
        for (const v of findInvalidClientActions(source)) {
            allViolations.push(`${file}:${v.line} uses invalid Action="${v.action}"`);
        }
    }

    assert.deepEqual(allViolations, [], `Invalid Menu Action literals found:\n${allViolations.join("\n")}`);
});

test("contract detectors catch bad patterns and ignore comments", () => {
    assert.deepEqual(
        findForbiddenServerCalls("economy.grant(player, 10)\n-- economy.spend(player, 5)\nprogress.increment(player, 1)"),
        [
            { line: 1, call: "economy.grant" },
            { line: 3, call: "progress.increment" },
        ]
    );
    assert.deepEqual(findForbiddenServerCalls("economy.add(player, 10)\nprogress.add(player, 1)"), []);

    assert.deepEqual(
        findInvalidClientActions('Action = "buy"\nAction = "redeem"\n-- Action = "bad"\nAction = "none"'),
        [{ line: 2, action: "redeem" }]
    );
});

test("capabilities using ctx.Remotes declare both Events and Functions in DEFINITION", () => {
    const violations = [];
    for (const realm of ["server", "client"]) {
        for (const file of collectRealmLuaFiles(realm)) {
            const source = readFileSync(file, "utf8");
            if (!/ctx\.Remotes\.(server|client)\(/.test(source)) {
                continue;
            }
            const defMatch = source.match(/local\s+DEFINITION\s*=\s*\{([^\r\n]*)/);
            if (!defMatch) {
                violations.push(`${file} uses ctx.Remotes without a local DEFINITION table`);
                continue;
            }
            if (!/\bEvents\s*=/.test(defMatch[1]) || !/\bFunctions\s*=/.test(defMatch[1])) {
                violations.push(`${file} DEFINITION must declare both Events and Functions`);
            }
        }
    }
    assert.deepEqual(violations, [], `Invalid Remotes DEFINITION:\n${violations.join("\n")}`);
});

test("every capability init.lua declares Id matching its capability folder name", () => {
    assert.ok(existsSync(CAPABILITIES_DIR), "expected capabilities directory");
    const caps = readdirSync(CAPABILITIES_DIR, { withFileTypes: true })
        .filter((d) => d.isDirectory())
        .sort((a, b) => a.name.localeCompare(b.name));

    const violations = [];
    for (const cap of caps) {
        for (const realm of ["shared", "server", "client"]) {
            const initPath = path.join(CAPABILITIES_DIR, cap.name, realm, "init.lua");
            if (!existsSync(initPath)) {
                continue;
            }
            const source = readFileSync(initPath, "utf8");
            const idPattern = new RegExp(`\\bId\\s*=\\s*["']${cap.name}["']`);
            const hasMatchingId = source
                .split(/\r?\n/)
                .some((rawLine) => idPattern.test(stripLineComment(rawLine)));
            if (!hasMatchingId) {
                violations.push(`${initPath.replace(/\\/g, "/")} must declare Id = "${cap.name}"`);
            }
        }
    }

    assert.deepEqual(violations, [], `Missing or mismatched capability Id:\n${violations.join("\n")}`);
});

function collectFiles(dir, ext) {
    if (!existsSync(dir)) {
        return [];
    }
    const files = [];
    const entries = readdirSync(dir, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name));
    for (const entry of entries) {
        if (entry.isDirectory() && entry.name === "node_modules") {
            continue;
        }
        const fullPath = path.join(dir, entry.name);
        if (entry.isDirectory()) {
            files.push(...collectFiles(fullPath, ext));
        } else if (entry.isFile() && entry.name.endsWith(ext)) {
            files.push(fullPath.replace(/\\/g, "/"));
        }
    }
    return files;
}

test("no capability .lua file calls Theme.resolve( (must use Theme.normalise()", () => {
    const luaFiles = collectFiles(CAPABILITIES_DIR, ".lua");
    assert.ok(luaFiles.length > 0, "expected at least one capability .lua file");

    const violations = [];
    for (const file of luaFiles) {
        const source = readFileSync(file, "utf8");
        const lines = source.split(/\r?\n/);
        for (const [index, rawLine] of lines.entries()) {
            const line = stripLineComment(rawLine);
            if (/\bTheme\.resolve\s*\(/.test(line)) {
                violations.push(`${file}:${index + 1} calls Theme.resolve( instead of Theme.normalise(`);
            }
        }
    }

    assert.deepEqual(violations, [], `Forbidden Theme.resolve( calls found:\n${violations.join("\n")}`);
});

const FORBIDDEN_RELATIVE_REQUIRE = /\brequire\s*\(\s*["']\.\//;

test("server/init.lua and client/init.lua must not use require('./...) (must use require(script.<Submodule>))", () => {
    assert.ok(existsSync(CAPABILITIES_DIR), "expected capabilities directory");
    const caps = readdirSync(CAPABILITIES_DIR, { withFileTypes: true })
        .filter((d) => d.isDirectory())
        .sort((a, b) => a.name.localeCompare(b.name));

    const violations = [];
    for (const cap of caps) {
        for (const realm of ["server", "client"]) {
            const initPath = path.join(CAPABILITIES_DIR, cap.name, realm, "init.lua");
            if (!existsSync(initPath)) {
                continue;
            }
            const source = readFileSync(initPath, "utf8");
            const lines = source.split(/\r?\n/);
            for (const [index, rawLine] of lines.entries()) {
                const line = stripLineComment(rawLine);
                if (FORBIDDEN_RELATIVE_REQUIRE.test(line)) {
                    violations.push(
                        `${initPath.replace(/\\/g, "/")}:${index + 1} uses relative string require("./...") instead of require(script.<Submodule>)`
                    );
                }
            }
        }
    }

    assert.deepEqual(violations, [], `Forbidden relative string require( calls found:\n${violations.join("\n")}`);
});

const MAX_LINES = 100;
const NODE_DATA_FILE_RE = /^(presets-.*|themes)\.mjs$/;

function assertMaxLines(files, maxLines = MAX_LINES) {
    const violations = [];
    for (const file of files) {
        const count = readFileSync(file, "utf8").replace(/\r?\n$/, "").split(/\r?\n/).length;
        if (count > maxLines) {
            violations.push(`${file} has ${count} lines (max ${maxLines})`);
        }
    }
    assert.deepEqual(violations, [], `Files exceeding ${maxLines} lines:\n${violations.join("\n")}`);
}

test("Guard 7: every src/framework .lua file must be <= 100 lines", () => {
    const luaFiles = collectFiles("src/framework", ".lua");
    assert.ok(luaFiles.length > 0, "expected at least one framework .lua file");
    assertMaxLines(luaFiles);
});

test("Guard 8: every non-data .mjs file in mcp/ and bot/ must be <= 100 lines", () => {
    const mjsFiles = [
        ...collectFiles("mcp", ".mjs").filter((file) => !NODE_DATA_FILE_RE.test(path.posix.basename(file))),
        ...collectFiles("bot", ".mjs"),
    ];
    assert.ok(mjsFiles.length > 0, "expected at least one .mjs file in mcp/ or bot/");
    assertMaxLines(mjsFiles);
});