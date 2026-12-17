#!/usr/bin/env bash
# Generates a new game in the monorepo: its folder, manifest, realm hosts and its
# per-game Rojo project. Nothing is written by hand.
#
# Usage: scripts/new-game.sh <Name> [Capability...]
#   Name        PascalCase game name and instance name (e.g. OrbRush)
#   Capability  capability ids this game composes (e.g. Feedback Monetization)
#
# The game folder is the kebab-case form of <Name> (OrbRush -> src/games/orb-rush),
# per the design spec's layout.
set -euo pipefail
cd "$(dirname "$0")/.."

NAME="${1:-}"
if [ -z "$NAME" ]; then
    echo "usage: scripts/new-game.sh <Name> [Capability...]" >&2
    echo "       scripts/new-game.sh --refresh <Name>   regenerate a game's Rojo project" >&2
    exit 2
fi
shift

# --refresh regenerates only the project file, from the capabilities the game's own
# manifest already declares, so adding a capability does not mean hand-writing JSON.
REFRESH=0
if [ "$NAME" = "--refresh" ]; then
    REFRESH=1
    NAME="${1:-}"
    if [ -z "$NAME" ]; then
        echo "usage: scripts/new-game.sh --refresh <Name>" >&2
        exit 2
    fi
    shift
fi

CAPABILITIES=()
while [ "$#" -gt 0 ]; do
    CAPABILITIES[${#CAPABILITIES[@]}]="$1"
    shift
done

if ! printf '%s' "$NAME" | grep -Eq '^[A-Z][A-Za-z0-9]*$'; then
    echo "error: <Name> must be PascalCase, letters and digits only (e.g. OrbRush)" >&2
    exit 2
fi

SLUG="$(printf '%s' "$NAME" | sed -E 's/([a-z0-9])([A-Z])/\1-\2/g' | tr '[:upper:]' '[:lower:]')"
GAME_DIR="src/games/$SLUG"
PROJECT="projects/$SLUG.project.json"

if [ "$REFRESH" -eq 1 ]; then
    if [ ! -f "$GAME_DIR/shared/Game.lua" ]; then
        echo "error: $GAME_DIR/shared/Game.lua does not exist, so there is nothing to refresh" >&2
        exit 1
    fi
    # The manifest is the source of truth: read the capabilities it already declares.
    CAPABILITIES=()
    while IFS= read -r capability; do
        CAPABILITIES[${#CAPABILITIES[@]}]="$capability"
    done < <(sed -n '/Capabilities = {/,/}/p' "$GAME_DIR/shared/Game.lua" | grep -oE '"[A-Za-z0-9_]+"' | tr -d '"')
    if [ "${#CAPABILITIES[@]}" -eq 0 ]; then
        echo "error: could not read any capability from $GAME_DIR/shared/Game.lua" >&2
        exit 1
    fi
    echo "refreshing $PROJECT for $NAME (${#CAPABILITIES[@]} capabilities)"
else
    if [ -e "$GAME_DIR" ]; then
        echo "error: $GAME_DIR already exists" >&2
        echo "hint: scripts/new-game.sh --refresh $NAME regenerates its project instead" >&2
        exit 1
    fi
    if [ -e "$PROJECT" ]; then
        echo "error: $PROJECT already exists" >&2
        exit 1
    fi
fi

# A capability must have a shared descriptor: it is what makes the capability
# resolvable in a realm where it has no part of its own, and it is what makes the
# mapped node a module instead of a folder.
if [ "${#CAPABILITIES[@]}" -gt 0 ]; then
    for capability in "${CAPABILITIES[@]}"; do
        if [ ! -d "src/framework/capabilities/$capability" ]; then
            echo "error: capability '$capability' does not exist under src/framework/capabilities" >&2
            exit 1
        fi
        if [ ! -f "src/framework/capabilities/$capability/shared/init.lua" ]; then
            echo "error: capability '$capability' needs a shared/init.lua descriptor" >&2
            exit 1
        fi
    done
fi

if [ "$REFRESH" -eq 0 ]; then
    mkdir -p "$GAME_DIR/shared" "$GAME_DIR/server" "$GAME_DIR/client"
fi
mkdir -p projects

# --- manifest -----------------------------------------------------------------
if [ "$REFRESH" -eq 0 ]; then
{
    echo "--!strict"
    echo "-- Composition: which capabilities this game uses, plus its config."
    echo ""
    echo "return {"
    echo "    Name = \"$NAME\","
    if [ "${#CAPABILITIES[@]}" -gt 0 ]; then
        echo "    Capabilities = {"
        for capability in "${CAPABILITIES[@]}"; do
            echo "        \"$capability\","
        done
        echo "    },"
    else
        echo "    Capabilities = {},"
    fi
    echo "    Config = {},"
    echo "}"
} > "$GAME_DIR/shared/Game.lua"

# --- hosts --------------------------------------------------------------------
{
    echo "--!strict"
    echo "-- $NAME server host: boots the framework with this game's manifest."
    echo ""
    echo "local ReplicatedStorage = game:GetService(\"ReplicatedStorage\")"
    echo "local ServerScriptService = game:GetService(\"ServerScriptService\")"
    echo ""
    echo "local Game = require(ReplicatedStorage.Games.$NAME.Game)"
    echo "local Runner = require(ServerScriptService.Framework.Platform.Runner)"
    echo ""
    echo "Runner.startServer(Game)"
} > "$GAME_DIR/server/Bootstrap.server.lua"

{
    echo "--!strict"
    echo "-- $NAME client host: boots the framework with this game's manifest."
    echo ""
    echo "local PlayersService = game:GetService(\"Players\")"
    echo "local ReplicatedStorage = game:GetService(\"ReplicatedStorage\")"
    echo ""
    echo "local Game = require(ReplicatedStorage.Games.$NAME.Game)"
    echo "local Runner = require(PlayersService.LocalPlayer.PlayerScripts.Framework.Platform.Runner)"
    echo ""
    echo "Runner.startClient(Game)"
} > "$GAME_DIR/client/Bootstrap.client.lua"
fi

# --- Rojo project -------------------------------------------------------------
# Rojo resolves $path from the project file's directory, hence ../src.
# A capability is mapped per realm, and only for the realms it actually has.
emit_realm_capabilities() { # $1 = realm (shared|server|client), $2 = indent
    local realm="$1"
    local indent="$2"
    if [ "${#CAPABILITIES[@]}" -gt 0 ]; then
        local capability
        for capability in "${CAPABILITIES[@]}"; do
            if [ -d "src/framework/capabilities/$capability/$realm" ]; then
                printf ',\n%s"%s": { "$path": "../src/framework/capabilities/%s/%s" }' \
                    "$indent" "$capability" "$capability" "$realm"
            fi
        done
    fi
    printf '\n'
}

{
    printf '{\n'
    printf '  "name": "%s",\n' "$NAME"
    printf '  "tree": {\n'
    printf '    "$className": "DataModel",\n\n'
    printf '    "Lighting": {\n'
    printf '      "$className": "Lighting",\n'
    printf '      "$properties": {\n'
    printf '        "Technology": "ShadowMap"\n'
    printf '      }\n'
    printf '    },\n\n'

    printf '    "ReplicatedStorage": {\n'
    printf '      "$className": "ReplicatedStorage",\n'
    printf '      "Framework": {\n'
    printf '        "$className": "Folder",\n'
    printf '        "Core": { "$path": "../src/framework/core" },\n'
    printf '        "Platform": { "$path": "../src/framework/platform/shared" },\n'
    printf '        "Capability": {\n          "$className": "Folder"'
    emit_realm_capabilities shared "          "
    printf '        }\n'
    printf '      },\n'
    printf '      "Games": { "$className": "Folder", "%s": { "$path": "../src/games/%s/shared" } }\n' "$NAME" "$SLUG"
    printf '    },\n\n'

    printf '    "ServerScriptService": {\n'
    printf '      "$className": "ServerScriptService",\n'
    printf '      "Framework": {\n'
    printf '        "$className": "Folder",\n'
    printf '        "Platform": { "$path": "../src/framework/platform/server" },\n'
    printf '        "Capability": {\n          "$className": "Folder"'
    emit_realm_capabilities server "          "
    printf '        }\n'
    printf '      },\n'
    printf '      "Games": { "$className": "Folder", "%s": { "$path": "../src/games/%s/server" } }\n' "$NAME" "$SLUG"
    printf '    },\n\n'

    printf '    "StarterPlayer": {\n'
    printf '      "StarterPlayerScripts": {\n'
    printf '        "$className": "StarterPlayerScripts",\n'
    printf '        "Framework": {\n'
    printf '          "$className": "Folder",\n'
    printf '          "Platform": { "$path": "../src/framework/platform/client" },\n'
    printf '          "Capability": {\n            "$className": "Folder"'
    emit_realm_capabilities client "            "
    printf '          }\n'
    printf '        },\n'
    printf '        "Games": { "$className": "Folder", "%s": { "$path": "../src/games/%s/client" } }\n' "$NAME" "$SLUG"
    printf '      }\n'
    printf '    }\n'
    printf '  }\n'
    printf '}\n'
} > "$PROJECT"

if [ "$REFRESH" -eq 1 ]; then
    echo "refreshed $PROJECT"
else
    echo "created $GAME_DIR and $PROJECT"
fi
if [ "${#CAPABILITIES[@]}" -gt 0 ]; then
    echo "capabilities: ${CAPABILITIES[*]}"
else
    echo "capabilities: (none)"
fi
