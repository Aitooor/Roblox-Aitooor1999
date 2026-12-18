// Luau source templates for scaffolded capabilities.

import { luaSerialize } from "./generator-lua.mjs";

export function descriptorSource(id, description, depends, priority) {
    return [
        "--!strict",
        `-- ${id}'s descriptor: ${description}`,
        "",
        "return {",
        `    Id = ${JSON.stringify(id)},`,
        `    Depends = ${luaSerialize(depends, 1)},`,
        `    Priority = ${priority},`,
        "}",
    ].join("\n");
}

export function pureModuleSource(id, pureModule) {
    return [
        "--!strict",
        `-- Pure ${id}/${pureModule} rules: deterministic, Roblox-free, and unit-tested.`,
        "",
        `local ${pureModule} = {}`,
        "",
        `export type Config = {`,
        "    Enabled: boolean,",
        "}",
        "",
        `function ${pureModule}.resolve(raw: any): Config`,
        `    local section = if type(raw) == "table" then raw.${id} else nil`,
        `    if type(section) ~= "table" then`,
        "        return { Enabled = true }",
        "    end",
        "    return {",
        "        Enabled = if type(section.Enabled) == \"boolean\" then section.Enabled else true,",
        "    }",
        "end",
        "",
        `return ${pureModule}`,
    ].join("\n");
}

export function specSource(id, pureModule) {
    return [
        "--!strict",
        `-- Run headless: luau tests/capabilities/${id}${pureModule}.spec.luau`,
        "",
        'local Assert = require("../../src/test/testkit/Assert")',
        `local ${pureModule} = require("../../src/framework/capabilities/${id}/shared/${pureModule}")`,
        "",
        `local defaults = ${pureModule}.resolve(nil)`,
        'Assert.isTrue(defaults.Enabled, "defaults to enabled")',
        "",
        `local disabled = ${pureModule}.resolve({ ${id} = { Enabled = false } })`,
        'Assert.isTrue(not disabled.Enabled, "respects explicit disable")',
        "",
        `print("${id}/${pureModule} tests passed")`,
    ].join("\n");
}
