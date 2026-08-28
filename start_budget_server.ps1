$ErrorActionPreference = 'Stop'

$projectPath = 'C:\path\to\your\flutter\project'
$dartPath = 'C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe'
$proxyLogPath = Join-Path $projectPath 'budget_proxy.log'
$proxyErrorLogPath = Join-Path $projectPath 'budget_proxy_error.log'

Set-Location $projectPath
& $dartPath run budget_server.dart >> $proxyLogPath 2>> $proxyErrorLogPath
