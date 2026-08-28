$ErrorActionPreference = 'Stop'

$projectPath = 'C:\path\to\your\flutter\project'
$tmole = Join-Path $env:APPDATA 'npm\tmole.cmd'
if (-not (Test-Path $tmole)) {
  throw 'Tunnelmole is not installed.'
}

$serverLogPath = Join-Path $projectPath 'budget_server.log'
$serverErrorLogPath = Join-Path $projectPath 'budget_server_error.log'
$tunnelLogPath = Join-Path $projectPath 'tunnelmole.log'
$tunnelErrorLogPath = Join-Path $projectPath 'tunnelmole_error.log'

Set-Location $projectPath
$env:Path = "C:\Program Files\nodejs;$env:APPDATA\npm;$env:Path"
$server = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue
if (-not $server) {
  Start-Process -FilePath 'powershell.exe' `
    -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', (Join-Path $projectPath 'start_budget_server.ps1') `
    -WorkingDirectory $projectPath `
    -RedirectStandardOutput $serverLogPath `
    -RedirectStandardError $serverErrorLogPath `
    -WindowStyle Hidden
}

$client = Get-CimInstance Win32_Process -Filter "Name = 'node.exe'" -ErrorAction SilentlyContinue | Where-Object {
  $_.ExecutablePath -eq 'C:\Program Files\nodejs\node.exe' -and $_.CommandLine -match 'tunnelmole'
}
if (-not $client) {
  Start-Process -FilePath $tmole `
    -ArgumentList '8080' `
    -WorkingDirectory $projectPath `
    -RedirectStandardOutput $tunnelLogPath `
    -RedirectStandardError $tunnelErrorLogPath `
    -WindowStyle Hidden
}