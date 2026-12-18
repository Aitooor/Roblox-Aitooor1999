#!/usr/bin/env node
// Zero-dependency MCP server (JSON-RPC 2.0 over stdio) for the Roblox GameFramework.
// Gives any AI client deterministic tools to inspect capabilities, scaffold new
// plug-and-play capabilities, compose games, verify the gate, and ship places.

import path from "node:path";
import { createInterface } from "node:readline";
import { fileURLToPath } from "node:url";
import { handleRequest as handle } from "./lib/server-handler.mjs";

const DEFAULT_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");

export function handleRequest(msg, repoRoot = DEFAULT_ROOT) {
    return handle(msg, repoRoot);
}
const isMain = process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);
if (isMain) {
    const rl = createInterface({ input: process.stdin, crlfDelay: Infinity });
    rl.on("line", (line) => {
        const trimmed = line.trim();
        if (!trimmed) {
            return;
        }
        let msg;
        try {
            msg = JSON.parse(trimmed);
        } catch {
            process.stdout.write(
                `${JSON.stringify({ jsonrpc: "2.0", id: null, error: { code: -32700, message: "Parse error" } })}\n`
            );
            return;
        }
        const reply = handleRequest(msg);
        if (reply !== null) {
            process.stdout.write(`${JSON.stringify(reply)}\n`);
        }
    });
}
