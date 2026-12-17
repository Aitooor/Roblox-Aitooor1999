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
