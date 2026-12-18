# Working together: two humans, many agents

This repository is worked on at the same time by two people (Aitor and his friend) and by
several AI agents, possibly from different providers. Nothing here depends on one agent tool.
The rule that makes it possible: **one task = one branch = one worktree = one agent**.

## Worktrees, not one shared folder

Each agent or person works in its own git worktree, so two agents never write the same files:

```bash
git fetch origin
git worktree add ../Roblox-<slug> -b <type>/<slug> origin/main
# ... work ...
git worktree remove ../Roblox-<slug>
```

- All worktrees share the same `.git`, so branches and history are shared, but the working
  directories are separate.
- `main` is always green. Work happens on a branch; it reaches `main` through a pull request.
- `.local/` (private baselines, big files) is per worktree and gitignored.

## Claim before you touch a shared file

Capability folders are isolated: one capability, one owner, no conflicts. The shared
"hot files" are the ones that need a claim:

- `CHANGELOG.md`
- `tests/scripts/api-contract.spec.mjs` (the `SOLID_CAPABILITY_DIRS` list)
- `AGENTS.md`, `docs/CONVENTIONS.md` and the docs index
- `mcp/lib/*.mjs`, `projects/*.json`, `scripts/*`
- `src/games/<game>/shared/Game.lua` (its manifest)

Claim = say it in the task's GitHub issue (or the Telegram topic) and put the issue number in
the branch name when there is one. Short rule: **if the file is not inside your capability or
task folder, claim it first**.

## Rebase and resolve

```bash
git pull --rebase origin main   # before every push
```

- Never `--force` a shared branch and never rewrite `main`.
- On a `CHANGELOG.md` conflict: keep both entries, yours on top.
- On the `SOLID_CAPABILITY_DIRS` conflict: keep every line, re-add yours.
- Never reformat or mass-renormalise a file you do not own; line-ending normalisation is done
  once on `main`, not in every branch.
- Never commit `build/`, `Packages/`, `sourcemap.json`, `.local/` or a `.rbxlx`.

## Pull requests

- Small: one capability refactor, one feature, or one doc.
- Title in Conventional Commits (`feat(scope): ...`, `refactor(scope): ...`), English.
- Body: what, why, how it was verified.
- The PR must include a `./scripts/verify.sh` run ending in `VERIFY OK`; CI runs the same gate.
- One human review for code and gameplay; docs can self-merge.
- Squash merge, delete the branch. Red CI blocks the merge.

## Agents

- Every agent starts by reading `AGENTS.md` (self-contained: no OpenCode memory, no Engram).
- An agent says at the start which worktree/branch it uses and at the end which files it
  touched.
- An agent never edits files owned by another agent; if it must, it asks in the issue/topic.
- Memory across sessions is the repository itself: `AGENTS.md`, `CHANGELOG.md`, `docs/plans/`,
  `docs/specs/`, `docs/lumen/`. No private memory service is required.
- Parallelism has a limit: at most one agent per capability folder or task folder. More agents
  means splitting the work by folder first.

## Telegram: one topic per task (planned)

The idea: one Telegram forum group, with **one topic per task or agent**, so work is
dispatched and followed from the phone without mixing contexts.

- Each topic maps to one task record: `topic id -> { branch, worktree, agent session, status }`.
- Suggested commands: `/task <idea>`, `/status`, `/claim`, `/verify`, `/pr`, `/merge`,
  `/cancel`.
- The bot is a thin dispatcher: it creates the worktree and the agent session, relays the
  human messages, and posts back the agent's summary plus the verify result in the same topic.
- Isolation is the point: two topics never share a worktree; the bot runs one agent per topic
  and enforces a global cap.
- The bot may open pull requests, but it never pushes to `main` or merges without a human.
- Secrets (bot token, GitHub token) live in the keychain or environment, never in the repo.
- Host it on an always-on machine (for example the Casa Arias minipc), not a laptop.
- Suggested topics: `#general` (humans), `#agents` (log), one per task, `#releases`,
  `#lumen` (the friend's game).
- The bot lives in `bot/` (zero npm dependencies); its commands and limits are in
  `bot/README.md`. v0 tracks one task per topic and emits `start`/`verify`/`pr` effects;
  wiring those effects to worktrees and `gh` is the next step.

## Working with the friend

- He owns his branch and his original Lumen project; agents here never touch his branch.
- The contract is this repository's docs: `AGENTS.md`, `docs/CONVENTIONS.md` and
  `docs/lumen/ANALYSIS-0.8.4.md`.
- When he sends a new Lumen version, compare it against the baseline hashes before porting.

## CI

`.github/workflows/verify.yml` runs the gate on every push and pull request: StyLua, Selene,
every Rojo project, Luau analyze, and all specs. A red run blocks the merge.
