// scaffoldCapability: creates a plug-and-play capability skeleton.

import { existsSync } from "node:fs";
import path from "node:path";
import { listCapabilities } from "./registry.mjs";
import { descriptorSource, pureModuleSource, specSource } from "./generator-capability-sources.mjs";
import { clientSource, serverSource } from "./generator-capability-runtime.mjs";
import { assertPascalCase, relPath, writeLf } from "./generator-util.mjs";

export function scaffoldCapability(repoRoot, params) {
    const id = params?.id;
    assertPascalCase(id, "Capability Id");

    const description = typeof params?.description === "string" && params.description.trim()
        ? params.description.trim()
        : `${id} capability.`;
    const depends = Array.isArray(params?.depends) ? params.depends : [];
    const priority = Number.isInteger(params?.priority) ? params.priority : 0;
    const realms = Array.isArray(params?.realms) && params.realms.length > 0
        ? params.realms
        : ["shared", "server"];
    const pureModule = params?.pureModule ? String(params.pureModule) : undefined;
    if (pureModule) {
        assertPascalCase(pureModule, "pureModule");
    }

    const known = new Set(listCapabilities(repoRoot).map((c) => c.id));
    for (const dep of depends) {
        if (!known.has(dep)) {
            throw new Error(`Unknown dependency '${dep}' in Depends`);
        }
    }

    const capDir = path.join(repoRoot, "src", "framework", "capabilities", id);
    if (!params?.overwrite && existsSync(capDir)) {
        throw new Error(`Capability '${id}' already exists. Pass overwrite: true to replace it.`);
    }

    const filesCreated = [];
    const emit = (file, source) => {
        writeLf(file, source);
        filesCreated.push(file);
    };

    emit(path.join(capDir, "shared", "init.lua"), descriptorSource(id, description, depends, priority));

    if (pureModule) {
        emit(path.join(capDir, "shared", `${pureModule}.lua`), pureModuleSource(id, pureModule));
        emit(
            path.join(repoRoot, "tests", "capabilities", `${id}${pureModule}.spec.luau`),
            specSource(id, pureModule),
        );
    }
    if (realms.includes("server")) {
        emit(path.join(capDir, "server", "init.lua"), serverSource(id, pureModule));
    }
    if (realms.includes("client")) {
        emit(path.join(capDir, "client", "init.lua"), clientSource(id));
    }

    return {
        id,
        depends,
        realms,
        pureModule: pureModule ?? null,
        filesCreated: filesCreated.map((f) => relPath(repoRoot, f)),
    };
}
