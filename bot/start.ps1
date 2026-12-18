# Starts the Telegram bot with the token from the environment (never from a file).
# Set it once in your own terminal: setx TELEGRAM_BOT_TOKEN "..."  (then reopen it),
# or export it in the shell. The private Roblox group id is the default.
if (-not $env:TELEGRAM_BOT_TOKEN) {
    Write-Error "Set TELEGRAM_BOT_TOKEN first (from Bitwarden), then run this again."
    exit 2
}
if (-not $env:TELEGRAM_CHAT_ID) {
    $env:TELEGRAM_CHAT_ID = "-1005744084268"
}
node (Join-Path $PSScriptRoot "server.mjs")
