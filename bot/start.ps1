# Starts the Telegram bot with the token from the environment (never from a file).
# -Clipboard reads it from the clipboard instead, so it never touches the repo or a log.
# Set it once in your own terminal: setx TELEGRAM_BOT_TOKEN "..."  (then reopen it).
param([switch]$Clipboard)

if (-not $env:TELEGRAM_BOT_TOKEN -and $Clipboard) {
    $copied = Get-Clipboard -Raw
    if ($copied) {
        $env:TELEGRAM_BOT_TOKEN = $copied.Trim()
    }
}
if (-not $env:TELEGRAM_BOT_TOKEN) {
    Write-Error "Set TELEGRAM_BOT_TOKEN first (from Bitwarden) or copy it and pass -Clipboard."
    exit 2
}
if (-not $env:TELEGRAM_CHAT_ID) {
    $env:TELEGRAM_CHAT_ID = "-1005744084268"
}
if (-not $env:TELEGRAM_OWNER_ID) {
    $env:TELEGRAM_OWNER_ID = "1604111582"
}
node (Join-Path $PSScriptRoot "server.mjs")
