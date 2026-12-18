// Resolves shell/tool environments and parses staged verification output.

import { existsSync } from "node:fs";
import path from "node:path";

export function resolveBash() {
    if (process.platform !== "win32") {
        return "bash";
    }
    const gitBash = "C:\\Program Files\\Git\\bin\\bash.exe";
    if (existsSync(gitBash)) {
        return gitBash;
    }
    return "bash";
}

export function buildToolEnv() {
    const env = { ...process.env };
    const home = env.USERPROFILE || env.HOME || "";
    const extra = [];
    if (home) {
        extra.push(path.join(home, ".rokit", "bin"));
    }
    if (env.LOCALAPPDATA) {
        extra.push(path.join(env.LOCALAPPDATA, "luau", "bin"));
    }
    if (extra.length > 0) {
        env.PATH = `${extra.join(path.delimiter)}${path.delimiter}${env.PATH ?? ""}`;
    }
    return env;
}

export function parseStages(output) {
    const stages = [];
    let current = null;
    for (const line of output.split(/\r?\n/)) {
        if (line.startsWith("==> ")) {
            current = { name: line.slice(4).trim(), lines: [] };
            stages.push(current);
        } else if (current) {
            current.lines.push(line);
        }
    }
    return stages.map((s) => ({
        name: s.name,
        linesCount: s.lines.length,
        tail: s.lines.slice(-10).join("\n"),
    }));
}
