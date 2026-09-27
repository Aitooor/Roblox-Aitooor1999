// Reads a secret from the macOS keychain. Secrets never live in the repo: the
// keychain is the recommended home for a Roblox API key.

import { spawnSync } from "node:child_process";

export const KEYCHAIN_SERVICE = "roblox-open-cloud";

export function readKeychain(service = KEYCHAIN_SERVICE) {
    if (process.platform !== "darwin") {
        return undefined;
    }
    const result = spawnSync("security", ["find-generic-password", "-s", service, "-w"], { encoding: "utf8" });
    if (result.status !== 0) {
        return undefined;
    }
    const stored = (result.stdout ?? "").trim();
    return stored === "" ? undefined : stored;
}
