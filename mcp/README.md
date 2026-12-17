# Roblox GameFactory MCP (`roblox-gamefactory`)

Zero-dependency Node.js MCP server (`stdio`) that exposes the Roblox GameFramework so **any AI client** (Antigravity, OpenCode, Cursor, Claude Desktop/Code, Gemini CLI) can create, extend, verify, and ship games without depending on a heavyweight model.

## 1. Connect from any AI client

Copy [`mcp.example.json`](mcp.example.json) into your AI client's MCP config (`mcp_config.json` / `mcp.json`). It pairs:

- **`roblox-gamefactory`**: creates plug-and-play capabilities, composes games, generates Rojo projects, runs `./scripts/verify.sh`, and runs `scripts/ship.sh`.
- **`Roblox_Studio`**: Roblox Studio's built-in MCP server (`%LOCALAPPDATA%\Roblox\mcp.bat`) for live playtesting, console logs, and viewport screenshots.

## 2. Tools exposed

| Tool | Purpose |
|---|---|
| `list_capabilities` | Lists all 60 framework capabilities, dependencies, priority, and realms. |
| `get_capability_details` | Reads a capability's descriptor and pure shared modules. |
| `list_presets` | Lists the 12 ready-to-use game blueprints (`simulator`, `endless-collectathon`, `timed-rounds`, `roguelike-arena`, `tycoon`, `obby`, `pvp-arena`, `tower-defense`, `survival-horror`, `party-minigames`, `sandbox-rp`, `minimal`). |
| `recommend_blueprint` | Recommends the best matching preset, theme, `cameraMode`, and capability additions for a 1-line game idea. |
| `list_themes` | Lists visual themes (`dark-dungeon`, `candy-pop`, `cyber-neon`, `sunset-adventure`) with UI palette, `Font`, `Style`, `Corner`, and `Environment` lighting. |
| `list_assets` | Lists curated, verified free Creator Store audio and 3D model IDs with optional filtering (`type`, `category`, `genre`, `query`). |
| `list_external_kits` | Lists curated CC0 external asset kits (3D models, PBR textures, UI icons) for `AssetKit`. |
| `list_games` | Lists existing games and their Rojo/publish status. |
| `inspect_game` | Reads an existing game's `Game.lua` manifest, capabilities, realms, and Rojo/publish configuration. |
| `scaffold_capability` | Creates a new plug-and-play capability (+ pure Luau module + headless test) without touching existing games. |
| `create_game` | Composes a new game with auto-resolved dependencies, optional `theme` and `cameraMode` (`TopDown`, `Isometric`, `ThirdPerson`, `OverShoulder`, `ThirdPersonWide`, `FirstPerson`, `FirstPersonBob`), manifest, hosts, Rojo project, and publish config. |
| `refresh_project` | Regenerates `projects/<slug>.project.json` from `Game.lua`. |
| `verify_project` | Runs `./scripts/verify.sh` and returns structured stage results. |
| `ship_game` | Runs `publish.mjs` + `storefront.mjs` (`dryRun: true` by default). |

## 3. One-prompt autonomous workflow

Use the `build_game_from_idea` prompt (e.g. `idea: "Archero 2"`):

1. Inspect existing capabilities, blueprints, themes, and audio assets (`list_capabilities`, `list_presets`, `list_themes`, `list_assets`).
2. Reuse everything already built.
3. Only scaffold missing reusable mechanics (`scaffold_capability`) with pure logic + headless tests.
4. Compose the new game (`create_game`), or inspect/update an existing one (`inspect_game`, `refresh_project`).
5. Prove zero regressions (`verify_project`).
6. Visually playtest in `Roblox_Studio` and dry-run `ship_game`.
