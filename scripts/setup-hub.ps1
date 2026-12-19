param(
    [string]$Token = "",
    [string]$Url = "https://aldoaitor.casaarias.eu/mcp",
    [ValidateSet("aitor", "aldo")][string]$Actor,
    [switch]$DryRun,
    [switch]$NoSync
)
$ErrorActionPreference = "Stop"
$previousToken = $env:SWARM_HUB_TOKEN
$previousUrl = $env:SWARM_HUB_URL
try {
    if ($Token) { $env:SWARM_HUB_TOKEN = $Token }
    $env:SWARM_HUB_URL = $Url
    $options = @("-I", "$PSScriptRoot\setup-hub.py")
    if ($Actor) { $options += @("--actor", $Actor) }
    if ($DryRun) { $options += "--dry-run" }
    if ($NoSync) { $options += "--no-sync" }
    if (Get-Command py.exe -ErrorAction SilentlyContinue) { & py.exe -3 @options }
    else { & python @options }
    if ($LASTEXITCODE) { throw "Hub setup failed. Python 3.11+ is required." }
} finally {
    $env:SWARM_HUB_TOKEN = $previousToken
    $env:SWARM_HUB_URL = $previousUrl
}
