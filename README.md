# Roblox — game code

Game code for a Roblox experience, written in **Luau** and versioned in git.
**Rojo** syncs this repository with Roblox Studio, **Wally** manages packages, and
**Selene** / **StyLua** / **Luau LSP** keep it clean and type-checked.

> Agent instructions and project memory live in this repository: [`AGENTS.md`](AGENTS.md)
> and [`docs/`](docs/). No external agent-memory system or config repo is required.
> Remote: `https://github.com/Aitooor/Roblox` (private).
> New game: [`docs/guides/how-to-create-a-game.md`](docs/guides/how-to-create-a-game.md) ·
> Publish: [`docs/guides/how-to-publish.md`](docs/guides/how-to-publish.md).

## Layout

```
src/
├── framework/  -> framework: core (pure kernel), platform (Roblox bindings), capabilities
├── games/      -> the games: orb-rush (a manifest + two hosts; no reusable logic)
├── ui/         -> client UI libraries
├── test/       -> test doubles (assert harness; not mapped into a game)
projects/       -> one Rojo project per game
```

## Toolchain

Versions are pinned in `rokit.toml`. Install them with [Rokit](https://github.com/rojo-rbx/rokit):

```bash
rokit install
wally install
```

## Everyday commands

```bash
rojo serve projects/orb-rush.project.json                          # dev: connect Roblox Studio
rojo build projects/orb-rush.project.json -o build/orb-rush.rbxlx  # build the place

./scripts/verify.sh                                                # stylua + selene + rojo + tests
luau tests/core/Util.spec.luau                                     # one pure-logic test
```

## Conventions

- `--!strict` in every module; annotate public APIs.
- 4-space indent, double quotes, no semicolons (enforced by StyLua).
- Server owns the truth; the client only requests actions (see [`AGENTS.md`](AGENTS.md)).
- English for code, comments and commits (Conventional Commits).

## Generated files (not committed)

`build/`, `Packages/`, `ServerPackages/`, `DevPackages/`, `sourcemap.json`,
`globalTypes.d.luau` and any exported `*.rbxl` / `*.rbxlx`.
