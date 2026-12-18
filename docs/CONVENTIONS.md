# Conventions

How code is written in this repository. `AGENTS.md` has the hard rules; this file explains how to
apply them.

## Language

- Code, comments, docs, commit messages and GitHub text: English.
- Talking to the user: Spanish (Aitor's language), unless asked otherwise.
- Conventional Commits: `feat(scope): ...`, `fix(scope): ...`, `refactor(scope): ...`,
  `docs(scope): ...`, `test(scope): ...`.

## Luau style

- `--!strict` at the top of every module.
- Services first: `local Players = game:GetService("Players")`, one per line.
- Shared shapes in `Types.lua` (`export type X = { ... }`); annotate every public function
  (`function Module.name(arg: Type): Return`).
- Prefer `table.clone`, `table.clear`, `if ... then ... else ...` expressions and interpolated
  strings (`` `Pet_{id}` ``).
- No globals; a module returns exactly one table. Type-only modules end with `return {}`.
- Keep comments for why, not what.

## SOLID and the 100-line cap

- One responsibility per module; split by behaviour, not by line count.
- `init.lua` is the composition root: build the state, wire the modules, return the api.
- Submodules take their dependencies explicitly (a `deps`/`env` table or parameters); no hidden
  globals.
- Shared pure logic lives in `shared/` and is unit-tested; server/client modules use it.
- No circular requires. A capability never reaches into another capability's internals: use
  `ctx.get("Capability")` and its returned api.
- When a directory is fully split, add it to `SOLID_CAPABILITY_DIRS` in
  `tests/scripts/api-contract.spec.mjs` (Guard 7) and note it in the CHANGELOG.

## Capability contract

- Descriptor in `shared/init.lua`: `{ Id = "<Folder name>" }`, plus `Depends` and `Priority` when
  needed.
- Realms: `shared/`, `server/`, `client/`; each may have an `init.lua`.
- Lifecycle: `Init(ctx) -> api`, `Start(ctx, api)`, `Destroy(ctx, api)`.
- Optional collaborators: `ctx.get(...)` only inside `Start` (never in `Init`).
- Remotes: `local DEFINITION = { Folder = "...", Events = { ... }, Functions = { ... } }` on one
  line, then `ctx.Remotes.server(DEFINITION)` / `ctx.Remotes.client(DEFINITION)`.
- The server validates every remote argument (type, range, ownership) and re-reads state on the
  server; never trust a client id, amount or position.

## Testing

- Pure logic: `tests/capabilities/<Module>.spec.luau` (run with `luau`).
- Tooling: `tests/scripts/*.spec.mjs` (Node) and `*.spec.sh` (bash).
- A bug fix gets a spec that fails before and passes after.

## Assets

- Only free assets: Creator Store with `maxPrice=0`, CC0 kits. `AssetKit` is the registry.
- An agent never uploads audio or assets.
