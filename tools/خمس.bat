@echo off
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"
title ADB Wireless QR Auto Connect

set "SELF=%~f0"
set "TEMP_PS1=%TEMP%\connect_phone_qr_runtime.ps1"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$lines = Get-Content -LiteralPath '%SELF%';" ^
  "$start = [Array]::IndexOf($lines, '###__POWERSHELL__###');" ^
  "if ($start -lt 0) { throw 'Embedded PowerShell payload was not found.' }" ^
  "$payload = $lines[($start + 1)..($lines.Length - 1)];" ^
  "Set-Content -LiteralPath '%TEMP_PS1%' -Value $payload -Encoding UTF8"

if errorlevel 1 (
    echo [ERROR] Failed to prepare runtime script.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP_PS1%"
set "EXITCODE=%ERRORLEVEL%"

echo.
if "%EXITCODE%"=="0" (
    echo [INFO] Completed.
    pause
    exit /b 0
)

echo [ERROR] Failed with exit code %EXITCODE%.
pause
exit /b %EXITCODE%

###__POWERSHELL__###
param()

$ErrorActionPreference = 'Stop'

function Write-Step {
    param(
        [string]$Text,
        [ConsoleColor]$Color = [ConsoleColor]::Yellow
    )

    Write-Host $Text -ForegroundColor $Color
}

function Show-Logo {
    Write-Host '╔═══════════════════════════════════════════════════════════════════════════════════════════════╗' -ForegroundColor Cyan
    Write-Host '║                                                                                               ║' -ForegroundColor Cyan
    Write-Host '║   ███████╗██╗  ██╗ █████╗ ██████╗  ██████╗  ██████╗ ██████╗ ██╗                               ║' -ForegroundColor White
    Write-Host '║   ██╔════╝██║  ██║██╔══██╗██╔══██╗██╔═══██╗██╔═══██╗██╔══██╗██║                               ║' -ForegroundColor White
    Write-Host '║   ███████╗███████║███████║██████╔╝██║   ██║██║   ██║██████╔╝██║                               ║' -ForegroundColor White
    Write-Host '║   ╚════██║██╔══██║██╔══██║██╔══██╗██║   ██║██║   ██║██╔══██╗██║                               ║' -ForegroundColor White
    Write-Host '║   ███████║██║  ██║██║  ██║██║  ██║╚██████╔╝╚██████╔╝██████╔╝██║                               ║' -ForegroundColor White
    Write-Host '║   ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝  ╚═════╝ ╚═════╝ ╚═╝                               ║' -ForegroundColor White
    Write-Host '╚═══════════════════════════════════════════════════════════════════════════════════════════════╝' -ForegroundColor Cyan
    Write-Host ''
}

function Resolve-AdbPaths {
    $candidates = @(
        'C:\Users\Sharoobi\AppData\Local\Android\Sdk\platform-tools\adb.exe',
        'C:\Program Files (x86)\APK Editor Studio\tools\adb.exe'
    )

    $paths = @()
    foreach ($path in $candidates) {
        if (Test-Path -LiteralPath $path) {
            $paths += (Resolve-Path -LiteralPath $path).Path
        }
    }

    $paths = $paths | Select-Object -Unique
    if (-not $paths) {
        throw 'adb.exe was not found in the known paths.'
    }

    return $paths
}

function Resolve-Python {
    foreach ($cmd in @('py', 'python')) {
        $found = Get-Command $cmd -ErrorAction SilentlyContinue
        if ($found) {
            return $cmd
        }
    }

    throw 'Python was not found in PATH.'
}

function Ensure-AdbWifiPyInstalled {
    param([string]$PythonCommand)

    & $PythonCommand -m pip show adb-wifi-py | Out-Null
    if ($LASTEXITCODE -eq 0) {
        return
    }

    Write-Step 'Installing adb-wifi-py for the current user...'
    & $PythonCommand -m pip install --user -U adb-wifi-py
    if ($LASTEXITCODE -ne 0) {
        throw 'Failed to install adb-wifi-py.'
    }
}

function Start-AdbServers {
    param([string[]]$AdbPaths)

    foreach ($adb in $AdbPaths) {
        & $adb start-server | Out-Null
    }
}

function Get-WirelessDevices {
    param([string]$AdbPath)

    $output = & $AdbPath devices
    return $output |
        Where-Object { $_ -match '^\d{1,3}(?:\.\d{1,3}){3}:\d+\s+device$' } |
        ForEach-Object { ($_ -split '\s+')[0] }
}

function Get-MdnsEndpoints {
    param(
        [string]$AdbPath,
        [ValidateSet('connect', 'pairing')]
        [string]$Mode
    )

    $token = if ($Mode -eq 'connect') { '_adb-tls-connect._tcp' } else { '_adb-tls-pairing._tcp' }
    $output = & $AdbPath mdns services 2>$null
    if (-not $output) {
        return @()
    }

    $endpoints = New-Object System.Collections.Generic.List[string]
    foreach ($line in $output) {
        if ($line -match [regex]::Escape($token) -and $line -match '(\d{1,3}(?:\.\d{1,3}){3}:\d+)') {
            $endpoints.Add($matches[1])
        }
    }

    return $endpoints | Select-Object -Unique
}

function Try-ConnectKnownEndpoints {
    param([string]$AdbPath)

    $endpoints = Get-MdnsEndpoints -AdbPath $AdbPath -Mode connect
    foreach ($endpoint in $endpoints) {
        $output = & $AdbPath connect $endpoint 2>&1
        $text = ($output | Out-String).Trim()
        if ($text) {
            Write-Host "[$endpoint] $text"
        }
    }

    return (Get-WirelessDevices -AdbPath $AdbPath)
}

function Set-WifiPreferred {
    $wifi = Get-NetConnectionProfile | Where-Object { $_.InterfaceAlias -eq 'Wi-Fi' } | Select-Object -First 1
    if (-not $wifi) {
        return
    }

    try {
        Set-NetIPInterface -InterfaceAlias 'Wi-Fi' -AddressFamily IPv4 -AutomaticMetric Disabled -InterfaceMetric 10 -ErrorAction Stop
    } catch {
    }
}

function Start-QrHelperWindow {
    param(
        [string]$PythonCommand,
        [string[]]$AdbPaths
    )

    $adbDirs = $AdbPaths | ForEach-Object { [System.IO.Path]::GetDirectoryName($_) } | Select-Object -Unique
    $helperPath = Join-Path $env:TEMP 'adb-wireless-qr-helper.cmd'
    $pathValue = (($adbDirs + @($env:PATH)) -join ';')

    $content = @"
@echo off
chcp 65001>nul
set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8
set PATH=$pathValue
title Scan This QR On Your Phone
echo.
echo ================================================
echo  On the phone:
echo  Settings ^> Developer options ^> Wireless debugging
echo  Pair device with QR code
echo ================================================
echo.
$PythonCommand -m adb_wifi_py
"@

    Set-Content -LiteralPath $helperPath -Value $content -Encoding ASCII
    Start-Process -FilePath 'cmd.exe' -ArgumentList @('/c', 'start', '""', "`"$helperPath`"") | Out-Null
}

function Wait-ForAutoConnect {
    param(
        [string]$AdbPath,
        [int]$TimeoutSeconds = 180
    )

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    $seen = @{}

    do {
        $devices = Get-WirelessDevices -AdbPath $AdbPath
        if ($devices) {
            return $devices
        }

        $endpoints = Get-MdnsEndpoints -AdbPath $AdbPath -Mode connect
        foreach ($endpoint in $endpoints) {
            if (-not $seen.ContainsKey($endpoint)) {
                $seen[$endpoint] = $true
                $output = & $AdbPath connect $endpoint 2>&1
                $text = ($output | Out-String).Trim()
                if ($text) {
                    Write-Host "[$endpoint] $text"
                }
            }
        }

        Start-Sleep -Seconds 2
    } while ((Get-Date) -lt $deadline)

    return @()
}

function Save-LastEndpoint {
    param(
        [string]$Path,
        [string[]]$Devices
    )

    $wireless = $Devices | Where-Object { $_ -match '^\d{1,3}(?:\.\d{1,3}){3}:\d+$' } | Select-Object -First 1
    if (-not $wireless) {
        return
    }

    $lines = @('# Auto-saved known wireless ADB endpoint', $wireless)
    Set-Content -LiteralPath $Path -Value $lines -Encoding ASCII
}

try {
    $adbPaths = Resolve-AdbPaths
    $primaryAdb = $adbPaths[0]
    $python = Resolve-Python
    $knownEndpointFile = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'adb-known-endpoints.txt'

    Write-Host ''
    Show-Logo
    Write-Host '============================================================' -ForegroundColor Cyan
    Write-Host ' ADB Wireless QR Auto Connect' -ForegroundColor Cyan
    Write-Host '============================================================' -ForegroundColor Cyan
    Write-Host "Primary ADB : $primaryAdb"
    Write-Host "Python      : $python"
    Write-Host ''

    Set-WifiPreferred
    Start-AdbServers -AdbPaths $adbPaths

    Write-Step 'Step 1: trying to connect any device that is already paired...'
    $devices = Try-ConnectKnownEndpoints -AdbPath $primaryAdb
    if ($devices) {
        Save-LastEndpoint -Path $knownEndpointFile -Devices $devices
        Write-Step 'Connected without QR:' Green
        $devices | ForEach-Object { Write-Host "  $_" }
        exit 0
    }

    Ensure-AdbWifiPyInstalled -PythonCommand $python

    Write-Step 'Step 2: opening QR helper window. Scan the QR and the laptop will connect automatically.'
    Start-QrHelperWindow -PythonCommand $python -AdbPaths $adbPaths

    $devices = Wait-ForAutoConnect -AdbPath $primaryAdb -TimeoutSeconds 180
    if ($devices) {
        Save-LastEndpoint -Path $knownEndpointFile -Devices $devices
        Write-Step 'Connected after QR scan:' Green
        $devices | ForEach-Object { Write-Host "  $_" }
        exit 0
    }

    throw 'No wireless device connected. Keep the phone on the same Wi-Fi hotspot, stay on the Wireless debugging page, then run again.'
} catch {
    Write-Error $_.Exception.Message
    exit 1
}
