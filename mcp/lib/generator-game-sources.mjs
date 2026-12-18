// Luau source templates for a generated game.

import { luaSerialize } from "./generator-lua.mjs";

export function manifestSource(title, presetId, name, capabilities, config) {
    return [
        "--!strict",
        `-- ${title}: generated via roblox-gamefactory using the '${presetId}' preset.`,
        "",
        "return {",
        `    Name = ${JSON.stringify(name)},`,
        `    Capabilities = ${luaSerialize(capabilities, 1)},`,
        `    Config = ${luaSerialize(config, 1)},`,
        "}",
    ].join("\n");
}

export function serverHostSource(name) {
    return [
        "--!strict",
        `-- ${name} server host: boots the framework with this game's manifest.`,
        "",
        'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
        'local ServerScriptService = game:GetService("ServerScriptService")',
        "",
        `local Game = require(ReplicatedStorage.Games.${name}.Game)`,
        'local Runner = require(ServerScriptService.Framework.Platform.Runner)',
        "",
        "Runner.startServer(Game)",
    ].join("\n");
}

export function clientHostSource(name) {
    return [
        "--!strict",
        `-- ${name} client host: boots the framework with this game's manifest.`,
        "",
        'local PlayersService = game:GetService("Players")',
        'local ReplicatedStorage = game:GetService("ReplicatedStorage")',
        "",
        `local Game = require(ReplicatedStorage.Games.${name}.Game)`,
        'local Runner = require(PlayersService.LocalPlayer.PlayerScripts.Framework.Platform.Runner)',
        "",
        "Runner.startClient(Game)",
    ].join("\n");
}
