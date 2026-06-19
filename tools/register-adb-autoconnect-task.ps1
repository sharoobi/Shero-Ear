param(
    [string]$TaskName = 'SheroEarAdbAutoConnect',
    [string]$WrapperPath = "D:\sen\tools\shero-ear-adb-autoconnect.cmd"
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $WrapperPath)) {
    throw "Wrapper not found: $WrapperPath"
}

$command = """$WrapperPath"""

$startupFolder = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup'
$startupLauncher = Join-Path $startupFolder 'SheroEarAdbAutoConnect.cmd'

Copy-Item -LiteralPath $WrapperPath -Destination $startupLauncher -Force
Set-ItemProperty `
    -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' `
    -Name $TaskName `
    -Value $command

try {
    schtasks /Create /TN $TaskName /SC ONLOGON /TR $command /RL LIMITED /F | Out-Null
    $taskCreated = $true
} catch {
    $taskCreated = $false
}

Write-Host "Startup launcher: $startupLauncher"
Write-Host "Run key: HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run\\$TaskName"
Write-Host "On-logon task created: $taskCreated"
