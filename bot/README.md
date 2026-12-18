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

Or, on Windows, `bot/start.ps1` does the same after you set `TELEGRAM_BOT_TOKEN` in your shell.

The token is read from the environment only. If it was ever pasted into a chat or a file,
revoke it with @BotFather (`/revoke`) and use the new one.

## Setup

1. Create the bot with @BotFather and keep the token in Bitwarden.
2. Add the bot to the group and give it permission to read and send messages.
3. Send one message in each topic, run the bot, and read the `chat.id` it prints when it
   ignores an unknown chat; put that id in `TELEGRAM_CHAT_ID`.
4. Run it again: it now answers only that group.

The board is saved in `.local/telegram/board.json` (gitignored), so a restart keeps the tasks.

## Commands

| Command | What it does |
|---|---|
| `/task <title>` | Opens a task in this topic (branch `task/<slug>`); one active task per topic |
| `/status` | This topic's task, or the whole board if there is none |
| `/verify` | Marks the task as verifying and emits a `verify` effect |
| `/pr` | Emits a `pr` effect once the task is verified |
| `/cancel` | Cancels this topic's task |
| `/help` | The command list |

## What v0 does and does not do

It parses commands, tracks one task per topic and persists the board. The `start`, `verify`
and `pr` effects are only logged: wiring them to worktrees, the verify gate and `gh pr create`
is the next step (see `docs/COLLABORATION.md`). The core is pure and tested in
`tests/scripts/telegram.spec.mjs`.
