// Shared helpers for the generators: naming, file writing, merging.

import { mkdirSync, writeFileSync } from "node:fs";
import path from "node:path";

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

export function isPlainObject(v) {
    return v !== null && typeof v === "object" && !Array.isArray(v);
}

export function writeLf(filePath, content) {
    mkdirSync(path.dirname(filePath), { recursive: true });
    const normalized = content.replace(/\r\n/g, "\n");
    writeFileSync(filePath, normalized.endsWith("\n") ? normalized : `${normalized}\n`, "utf8");
}

export function deepMerge(base, extra) {
    if (!isPlainObject(base) || !isPlainObject(extra)) {
        return extra;
    }
    const out = { ...base };
    for (const [k, v] of Object.entries(extra)) {
        out[k] = isPlainObject(v) && isPlainObject(out[k]) ? deepMerge(out[k], v) : v;
    }
    return out;
}

export function relPath(repoRoot, file) {
    return path.relative(repoRoot, file).replace(/\\/g, "/");
}
