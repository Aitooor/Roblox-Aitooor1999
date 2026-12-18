import { execFile } from "node:child_process";
import { existsSync } from "node:fs";
import { join } from "node:path";
import { promisify } from "node:util";

const exec = promisify(execFile);
const defaultRun = (cmd, args, opts) => exec(cmd, args, opts);
const BASH = process.platform === "win32" ? "C:\\Program Files\\Git\\bin\\bash.exe" : "bash";
const VERIFY_CMD = 'export PATH="$HOME/.rokit/bin:$LOCALAPPDATA/luau/bin:$PATH" && ./scripts/verify.sh';

function redact(text) {
    let out = String(text || "")
        .replace(/\b(gh[psou]_[A-Za-z0-9_]+|github_pat_[A-Za-z0-9_]+|bot\d+:[A-Za-z0-9_-]+)\b/g, "[REDACTED]")
        .replace(/(https?:\/\/)([^:@\s]+:)?([^@\s]+)@/g, "$1[REDACTED]@")
        .replace(/(Bearer\s+)\S+/gi, "$1[REDACTED]");
    for (const key of ["TELEGRAM_BOT_TOKEN", "GH_TOKEN", "GITHUB_TOKEN"]) {
        const val = process.env[key];
        if (val) out = out.replaceAll(val, "[REDACTED]");
    }
    return out;
}

function summarize(err) {
    const raw = redact(err?.stderr || err?.stdout || err?.message || "unknown error").trim();
    const lines = raw.split(/\r?\n/).filter(Boolean);
    return lines.slice(-5).join(" | ").slice(0, 300) || "unknown error";
}

function worktreePath(repo, branch) {
    const slug = String(branch || "").split("/").pop() || "task";
    return join(repo, ".local", "worktrees", slug);
}

function taskCwd(repo, branch) {
    if (!branch) return repo;
    const dir = worktreePath(repo, branch);
    return existsSync(dir) ? dir : repo;
}

export async function executeEffect(effect, opts = {}) {
    if (!effect || !effect.type) return null;
    const repo = opts.repo || process.cwd();
    const run = opts.run || defaultRun;
    const branch = effect.task?.branch;

    if (effect.type === "start") {
        if (!branch) return null;
        const dir = worktreePath(repo, branch);
        try {
            await run("git", ["worktree", "add", "-B", branch, dir, "main"], { cwd: repo });
            return `Worktree listo en ${dir} (${branch})`;
        } catch (err) {
            return `Error al crear worktree: ${summarize(err)}`;
        }
    }

    if (effect.type === "verify") {
        const cwd = taskCwd(repo, branch);
        try {
            await run(BASH, ["-lc", VERIFY_CMD], { cwd });
            return "VERIFY OK";
        } catch (err) {
            return `VERIFY FAILED: ${summarize(err)}`;
        }
    }

    if (effect.type === "pr") {
        if (!branch) return null;
        const cwd = taskCwd(repo, branch);
        try {
            await run("git", ["push", "-u", "origin", branch], { cwd });
            const res = await run("gh", ["pr", "create", "--fill", "--head", branch], { cwd });
            const out = redact(res?.stdout).trim();
            const match = out.match(/https:\/\/\S+/);
            return match ? match[0] : out || "PR created";
        } catch (err) {
            return `PR FAILED: ${summarize(err)}`;
        }
    }

    return null;
}
