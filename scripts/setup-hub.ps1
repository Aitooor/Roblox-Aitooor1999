param(
    [string]$Token = "",
    [string]$Url = "https://aldoaitor.casaarias.eu/mcp"
)

$ErrorActionPreference = "Stop"

# 1. Resolve token from arg, env var, local gitignored file, or interactive prompt
if (-not $Token) { $Token = $env:SWARM_HUB_TOKEN }
if (-not $Token -and (Test-Path ".local\hub-tokens\aitor.token")) {
    $Token = (Get-Content -Raw ".local\hub-tokens\aitor.token").Trim()
}
if (-not $Token) {
    $sec = Read-Host "Pega tu token del Swarm Hub (hub_...)" -AsSecureString
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    try { $Token = [Runtime.InteropServices.Marshal]::PtrToStringAuto($ptr).Trim() }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
}
if ($Token -notmatch '^hub_[0-9a-f]{64}$') {
    throw "Token invalido: debe empezar por 'hub_' seguido de 64 caracteres hex."
}

$h = $env:USERPROFILE
$stamp = Get-Date -Format "yyyyMMddHHmmss"
$configured = @()

function Backup-IfExists($path) {
    if (Test-Path $path) { Copy-Item $path "$path.bak-$stamp" -Force }
}

function Ensure-Parent($path) {
    $dir = Split-Path $path -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
}

# Antigravity
$agDir = "$h\.gemini\config"
if (Test-Path $agDir) {
    $p = "$agDir\mcp_config.json"
    Backup-IfExists $p
    $json = if (Test-Path $p) { Get-Content -Raw $p | ConvertFrom-Json } else { [pscustomobject]@{} }
    if (-not $json.mcpServers) { $json | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{}) }
    $entry = [pscustomobject]@{
        serverUrl = $Url
        headers   = [pscustomobject]@{ Authorization = "Bearer $Token"; "X-Hub-Client" = "antigravity" }
    }
    $json.mcpServers | Add-Member -NotePropertyName "swarm-hub" -NotePropertyValue $entry -Force
    $json | ConvertTo-Json -Depth 10 | Set-Content -Encoding utf8 $p
    $configured += "Antigravity ($p)"
}

# VS Code
$vsDir = "$env:APPDATA\Code\User"
if (Test-Path $vsDir) {
    $p = "$vsDir\mcp.json"
    Backup-IfExists $p
    $json = if (Test-Path $p) { Get-Content -Raw $p | ConvertFrom-Json } else { [pscustomobject]@{} }
    if (-not $json.servers) { $json | Add-Member -NotePropertyName servers -NotePropertyValue ([pscustomobject]@{}) }
    $entry = [pscustomobject]@{
        type    = "http"
        url     = $Url
        headers = [pscustomobject]@{ Authorization = "Bearer $Token"; "X-Hub-Client" = "vscode" }
    }
    $json.servers | Add-Member -NotePropertyName "swarm-hub" -NotePropertyValue $entry -Force
    $json | ConvertTo-Json -Depth 10 | Set-Content -Encoding utf8 $p
    $configured += "VS Code ($p)"
}

# Cursor
$cuDir = "$h\.cursor"
if (Test-Path $cuDir) {
    $p = "$cuDir\mcp.json"
    Backup-IfExists $p
    $json = if (Test-Path $p) { Get-Content -Raw $p | ConvertFrom-Json } else { [pscustomobject]@{} }
    if (-not $json.mcpServers) { $json | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{}) }
    $entry = [pscustomobject]@{
        url     = $Url
        headers = [pscustomobject]@{ Authorization = "Bearer $Token"; "X-Hub-Client" = "cursor" }
    }
    $json.mcpServers | Add-Member -NotePropertyName "swarm-hub" -NotePropertyValue $entry -Force
    $json | ConvertTo-Json -Depth 10 | Set-Content -Encoding utf8 $p
    $configured += "Cursor ($p)"
}

# Codex
$cxPath = "$h\.codex\config.toml"
if (Test-Path $cxPath) {
    Backup-IfExists $cxPath
    $cx = Get-Content -Raw $cxPath
    $cx = [regex]::Replace($cx, '(?ms)\r?\n?\[mcp_servers\.swarm-hub\].*?(?=\r?\n\[|\z)', '')
    $block = "`n[mcp_servers.swarm-hub]`nurl = `"$Url`"`nhttp_headers = { Authorization = `"Bearer $Token`", `"X-Hub-Client`" = `"codex`" }`n"
    Set-Content -NoNewline -Encoding utf8 $cxPath ($cx.TrimEnd() + "`n" + $block)
    $configured += "Codex ($cxPath)"
}

# OpenCode
foreach ($ocPath in @("$h\.config\opencode\opencode.jsonc", "$h\.config\opencode\opencode.json")) {
    if (Test-Path $ocPath) {
        Backup-IfExists $ocPath
        $oc = Get-Content -Raw $ocPath
        if ($oc -match '"swarm-hub"\s*:') {
            $configured += "OpenCode (ya configurado: $ocPath)"
        } else {
            $entry = "    `"swarm-hub`": {`n      `"type`": `"remote`",`n      `"url`": `"$Url`",`n      `"headers`": { `"Authorization`": `"Bearer $Token`", `"X-Hub-Client`": `"opencode`" },`n      `"enabled`": true`n    },`n"
            $updated = [regex]::Replace($oc, '("mcp"\s*:\s*\{\r?\n)', "`$1$entry", 1)
            if ($updated -ne $oc) {
                Set-Content -NoNewline -Encoding utf8 $ocPath $updated
                $configured += "OpenCode ($ocPath)"
            }
        }
        break
    }
}

# Claude Code CLI
$claude = Get-Command claude -ErrorAction SilentlyContinue
if ($claude) {
    $ErrorActionPreference = "Continue"
    & $claude.Source mcp remove --scope user swarm-hub *> $null
    & $claude.Source mcp add --transport http --scope user swarm-hub $Url --header "Authorization: Bearer $Token" --header "X-Hub-Client: claude-code" *> $null
    if ($LASTEXITCODE -eq 0) { $configured += "Claude Code CLI" }
    $ErrorActionPreference = "Stop"
}

Write-Host ""
Write-Host "=== Swarm Hub configurado ===" -ForegroundColor Green
if ($configured.Count -eq 0) {
    Write-Host "No se detectaron apps locales; usa ChatGPT Actions con https://aldoaitor.casaarias.eu/v1/openapi.json" -ForegroundColor Yellow
} else {
    $configured | ForEach-Object { Write-Host "  [OK] $_" }
}
Write-Host ""
Write-Host "=== Toolchain de Roblox ===" -ForegroundColor Cyan
foreach ($tool in @("git", "rokit", "wally", "stylua", "selene", "rojo", "luau")) {
    $ok = [bool](Get-Command $tool -ErrorAction SilentlyContinue)
    $mark = if ($ok) { "[OK]" } else { "[FALTA]" }
    Write-Host "  $mark $tool"
}
Write-Host ""
Write-Host "Reinicia las apps de IA que tengas abiertas para cargar swarm-hub."
Write-Host "Panel visual: https://aldoaitor.casaarias.eu/ui"
