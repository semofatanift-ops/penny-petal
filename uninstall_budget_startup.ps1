$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
Unregister-ScheduledTask -TaskName 'CuteBudget' -Confirm:$false -ErrorAction SilentlyContinue
Remove-ItemProperty -Path $runKey -Name 'CuteBudget' -ErrorAction SilentlyContinue
Write-Output 'Cute Budget automatic startup has been disabled.'