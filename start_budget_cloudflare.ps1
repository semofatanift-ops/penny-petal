$ErrorActionPreference = 'Stop'

$projectPath = 'C:\path\to\your\flutter\project'
$cloudflared = (Get-Command cloudflared -ErrorAction SilentlyContinue).Source
if (-not $cloudflared) {
  $cloudflared = 'C:\Program Files (x86)\cloudflared\cloudflared.exe'
}

if (-not (Test-Path $cloudflared)) {
  throw 'cloudflared is not installed.'
}

$serverLogPath = Join-Path $projectPath 'budget_server.log'
$serverErrorLogPath = Join-Path $projectPath 'budget_server_error.log'
$tunnelLogPath = Join-Path $projectPath 'cloudflared.log'
$tunnelErrorLogPath = Join-Path $projectPath 'cloudflared_error.log'

Set-Location $projectPath
$server = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue
if (-not $server) {
  Start-Process -FilePath 'powershell.exe' `
    -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', (Join-Path $projectPath 'start_budget_server.ps1') `
    -WorkingDirectory $projectPath `
    -RedirectStandardOutput $serverLogPath `
    -RedirectStandardError $serverErrorLogPath `
    -WindowStyle Hidden
}

$client = Get-Process cloudflared -ErrorAction SilentlyContinue
if (-not $client) {
  Start-Process -FilePath $cloudflared `
    -ArgumentList 'tunnel', '--url', 'http://127.0.0.1:8080', '--no-autoupdate' `
    -WorkingDirectory $projectPath `
    -RedirectStandardOutput $tunnelLogPath `
    -RedirectStandardError $tunnelErrorLogPath `
    -WindowStyle Hidden
}