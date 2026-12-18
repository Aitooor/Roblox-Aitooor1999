// Luau source templates for scaffolded capability server/client entry points.

export function serverSource(id, pureModule) {
    const requirePure = pureModule
        ? `\nlocal ${pureModule} = require(ReplicatedStorage.Framework.Capability.${id}.${pureModule})\n`
        : "\n";
    const resolveLine = pureModule
        ? `    local settings = ${pureModule}.resolve(ctx.Config)\n`
        : "";
    return [
        "--!strict",
        `-- ${id} (server): authoritative server logic for ${id}.`,
        "",
        'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
        requirePure + 'local Signal = require(ReplicatedStorage.Framework.Core.Signal)',
        "",
        `local ${id} = { Id = ${JSON.stringify(id)} }`,
        "",
        `function ${id}.Init(ctx: any): any`,
        resolveLine + "    local changed = Signal.new()",
        "    local log = ctx.Logger",
        "    if log then",
        `        log:info("${id} initialized")`,
        "    end",
        "    return {",
        "        changed = changed,",
        ...(pureModule ? ["        settings = settings,"] : []),
        "    }",
        "end",
        "",
        "-- Read optional collaborators in Start, never in Init.",
        `function ${id}.Start(_ctx: any, _api: any) end`,
        "",
        `return ${id}`,
    ].join("\n");
}

export function clientSource(id) {
    return [
        "--!strict",
        `-- ${id} (client): presentation and input requests for ${id}.`,
        "",
        `local ${id} = { Id = ${JSON.stringify(id)} }`,
        "",
        `function ${id}.Init(_ctx: any): any`,
        "    return {}",
        "end",
        "",
        `function ${id}.Start(_ctx: any, _api: any) end`,
        "",
        `return ${id}`,
    ].join("\n");
}
