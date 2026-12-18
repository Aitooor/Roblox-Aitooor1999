# Telegram bot

A tiny dispatcher so the **Roblox** group (topics `Crear`, `Pensar Ideas`, `General`) can drive
work on this repo: **one topic = one task**. Zero npm dependencies, Node 20+.

## Run

The home of the bot is the private group **Roblox** (`-1005744084268`), with the topics
`Todos`, `Crear`, `Pensar Ideas` and `General`, and the bot is **@roblox_aido_aitor_bot**.

```powershell
$env:TELEGRAM_BOT_TOKEN = "..."   # from Bitwarden, never from the repo
$env:TELEGRAM_CHAT_ID = "-1005744084268"
node bot/server.mjs
```

`TELEGRAM_OWNER_ID` (default in `start.ps1`) also lets the owner use the bot in private chat;
everything else is ignored.

Or, on Windows, `bot/start.ps1` does the same after you set `TELEGRAM_BOT_TOKEN` in your shell.

The token is read from the environment only. If it was ever pasted into a chat or a file,
revoke it with @BotFather (`/revoke`) and use the new one.

## Setup

1. Create the bot with @BotFather and keep the token in Bitwarden.
2. Add the bot to the group and give it permission to read and send messages.
3. Send one message in each topic, run the bot, and read the `chat.id` it prints when it
   ignores an unknown chat; put that id in `TELEGRAM_CHAT_ID`.
4. Run it again: it now answers only that group.

The board, the topic roles and the polling offset are saved in
`.local/telegram/{board,topics,offset}.json` (gitignored), so a restart keeps them.

## Roles per topic

Each topic has a role, and the same bot behaves differently in each one:

| Topic example | Role | Commands |
|---|---|---|
| `Crear` | `builder` | `/task`, `/verify`, `/pr`, `/cancel`, `/status` |
| `Pensar Ideas` | `brainstorm` | `/idea`, `/status` |
| `Logs` | `observer` | `/status` |
| `General` | `chat` | `/status` |

A new topic starts as `chat`. Change it with `/role chat|builder|brainstorm|observer`; `/help`
and `/role` work everywhere. An unassigned topic also learns from its first command (`/idea`
makes it `brainstorm`, `/task` makes it `builder`), so the usual setup is zero. One topic =
one task, so parallel topics do not collide.

## What v0 does and does not do

It parses commands, tracks one task per topic and persists the board. Replies are paced per
topic (1.2 s) and messages older than 3 minutes are dropped, so a restart or a burst never
floods the group. The `start`, `verify` and `pr` effects are only logged: wiring them to
worktrees, the verify gate and `gh pr create` is the next step (see `docs/COLLABORATION.md`).
The core is pure and tested in `tests/scripts/telegram.spec.mjs`.
