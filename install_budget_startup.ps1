$ErrorActionPreference = 'Stop'

$projectPath = 'C:\path\to\your\flutter\project'
$launcherPath = Join-Path $projectPath 'start_budget_tunnelmole.ps1'
$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$taskName = 'CuteBudget'
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$launcherPath`""
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERDOMAIN\$env:USERNAME
$settings = New-ScheduledTaskSettingsSet `
  -Hidden `
  -StartWhenAvailable `
  -RestartCount 3 `
  -RestartInterval (New-TimeSpan -Minutes 1) `
  -MultipleInstances IgnoreNew `
  -ExecutionTimeLimit ([TimeSpan]::Zero) `
  -AllowStartIfOnBatteries `
  -DontStopIfGoingOnBatteries

if (-not (Test-Path $launcherPath)) {
  throw "Launcher not found: $launcherPath"
}

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null
Remove-ItemProperty -Path $runKey -Name 'CuteBudget' -ErrorAction SilentlyContinue
Write-Output 'Cute Budget will start automatically when your Windows account signs in.'
Write-Output 'Windows will retry it up to three times if it stops.'