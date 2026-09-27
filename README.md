# Roblox — game code

Game code for a Roblox experience, written in **Luau** and versioned in git.
**Rojo** syncs this repository with Roblox Studio, **Wally** manages packages, and
**Selene** / **StyLua** / **Luau LSP** keep it clean and type-checked.

> Configuration, rules and memory for this project live in the opencode config:
> `/Applications/Aitor/OpenCode/Roblox/`.
> Remote: `https://github.com/Aitooor/Roblox` (private).

## Layout

```
src/
├── shared/   -> ReplicatedStorage.Shared  (modules and types shared by both realms)
├── server/   -> ServerScriptService       (authoritative logic)
└── client/   -> StarterPlayerScripts      (input, camera, UI)
```

## Toolchain

Versions are pinned in `rokit.toml`. Install them with [Rokit](https://github.com/rojo-rbx/rokit):

```bash
rokit install
wally install
```

## Everyday commands

```bash
rojo serve                                            # dev: connect Roblox Studio
rojo build default.project.json -o build/game.rbxlx   # build the place
rojo sourcemap default.project.json --output sourcemap.json

stylua --check .                                      # formatting
selene src/                                           # lint
luau-lsp analyze --sourcemap=sourcemap.json src/      # type check
luau tests/Util.spec.luau                              # headless pure-logic tests
```

## Conventions

- `--!strict` in every module; annotate public APIs.
- 4-space indent, double quotes, no semicolons (enforced by StyLua).
- Server owns the truth; the client only requests actions (see the opencode rules).
- English for code, comments and commits (Conventional Commits).

## Generated files (not committed)

`build/`, `Packages/`, `ServerPackages/`, `DevPackages/`, `sourcemap.json`,
`globalTypes.d.luau` and any exported `*.rbxl` / `*.rbxlx`.
