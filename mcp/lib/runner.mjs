// Runs repository verification and shipping scripts across Windows and POSIX.

import { spawnSync } from "node:child_process";
import { existsSync } from "node:fs";
import path from "node:path";
import { buildToolEnv, parseStages, resolveBash } from "./runner-env.mjs";

export function verifyProject(repoRoot) {
    const bash = resolveBash();
    const result = spawnSync(bash, ["./scripts/verify.sh"], {
        cwd: repoRoot,
        env: buildToolEnv(),
        encoding: "utf8",
        maxBuffer: 16 * 1024 * 1024,
    });
    const stdout = result.stdout ?? "";
    const stderr = result.stderr ?? "";
    const ok = result.status === 0;
    return {
        ok,
        exitCode: result.status ?? -1,
        stages: parseStages(stdout),
        tail: (stdout + (stderr ? `\n${stderr}` : "")).split(/\r?\n/).slice(-40).join("\n"),
    };
}

export function shipGame(repoRoot, { slug, dryRun = true }) {
    if (typeof slug !== "string" || slug.trim() === "") {
        throw new Error("A game slug is required");
    }
    const project = path.join("projects", `${slug}.project.json`);
    const publish = path.join("projects", `${slug}.publish.json`);
    const rbxlx = path.join("build", `${slug}.rbxlx`);

    if (!existsSync(path.join(repoRoot, project)) || !existsSync(path.join(repoRoot, publish))) {
        throw new Error(`Missing ${project} or ${publish}. Create the game first.`);
    }

    const env = buildToolEnv();
    const pubArgs = ["scripts/publish.mjs", "--project", project, "--publish", publish, "--rbxlx", rbxlx];
    const storeArgs = ["scripts/storefront.mjs", "--project", publish];
    if (dryRun) {
        pubArgs.push("--dry-run");
        storeArgs.push("--dry-run");
    }

    const pub = spawnSync("node", pubArgs, { cwd: repoRoot, env, encoding: "utf8" });
    if (pub.status !== 0) {
        return {
            ok: false,
            dryRun,
            step: "publish",
            stdout: pub.stdout ?? "",
            stderr: pub.stderr ?? "",
        };
    }

    const store = spawnSync("node", storeArgs, { cwd: repoRoot, env, encoding: "utf8" });
    return {
        ok: store.status === 0,
        dryRun,
        step: store.status === 0 ? "done" : "storefront",
        stdout: `${pub.stdout ?? ""}\n${store.stdout ?? ""}`.trim(),
        stderr: `${pub.stderr ?? ""}\n${store.stderr ?? ""}`.trim(),
        artDir: `build/storefront/${slug}/`,
    };
}
