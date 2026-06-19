param(
    [string]$PrimaryAdbPath = "C:\Users\Sharoobi\AppData\Local\Android\Sdk\platform-tools\adb.exe",
    [string]$SecondaryAdbPath = "C:\Program Files (x86)\APK Editor Studio\tools\adb.exe",
    [int]$ConnectTimeoutSeconds = 20,
    [int]$PairingTimeoutSeconds = 180
)

$ErrorActionPreference = 'Stop'

function Resolve-AdbPath {
    param([string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "ADB not found: $Path"
    }

    return (Resolve-Path -LiteralPath $Path).Path
}

function Start-AdbServer {
    param([string[]]$Paths)

    foreach ($path in $Paths) {
        & $path start-server | Out-Null
    }
}

function Get-WirelessDeviceSerials {
    param([string]$AdbPath)

    $output = & $AdbPath devices
    return $output |
        Where-Object { $_ -match '(\d{1,3}(?:\.\d{1,3}){3}:\d+|.*_adb-tls-connect\._tcp)\s+device$' } |
        ForEach-Object { ($_ -split '\s+')[0] }
}

function Get-MdnsServiceLines {
    param([string]$AdbPath)

    $output = & $AdbPath mdns services 2>$null
    if (-not $output) {
        return @()
    }

    return $output
}

function Get-ConnectEndpoints {
    param([string]$AdbPath)

    $lines = Get-MdnsServiceLines -AdbPath $AdbPath
    $endpoints = New-Object System.Collections.Generic.List[string]

    foreach ($line in $lines) {
        if ($line -match '_adb-tls-connect\._tcp' -and $line -match '(\d{1,3}(?:\.\d{1,3}){3}:\d+)') {
            $endpoints.Add($matches[1])
        }
    }

    return $endpoints | Select-Object -Unique
}

function Connect-MdnsEndpoints {
    param(
        [string]$AdbPath,
        [string[]]$Endpoints
    )

    $results = New-Object System.Collections.Generic.List[string]
    foreach ($endpoint in $Endpoints) {
        $output = & $AdbPath connect $endpoint 2>&1
        $results.Add((($output | Out-String).Trim()))
    }

    return $results
}

function Wait-ForConnect {
    param(
        [string]$AdbPath,
        [int]$TimeoutSeconds
    )

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    do {
        $serials = Get-WirelessDeviceSerials -AdbPath $AdbPath
        if ($serials) {
            return $serials
        }

        $endpoints = Get-ConnectEndpoints -AdbPath $AdbPath
        if ($endpoints) {
            [void](Connect-MdnsEndpoints -AdbPath $AdbPath -Endpoints $endpoints)
        }

        Start-Sleep -Seconds 2
    } while ((Get-Date) -lt $deadline)

    return @()
}

function Ensure-ExistingWirelessConnection {
    param(
        [string]$AdbPath,
        [int]$TimeoutSeconds
    )

    $current = Get-WirelessDeviceSerials -AdbPath $AdbPath
    if ($current) {
        return $current
    }

    $endpoints = Get-ConnectEndpoints -AdbPath $AdbPath
    if ($endpoints) {
        [void](Connect-MdnsEndpoints -AdbPath $AdbPath -Endpoints $endpoints)
        return (Wait-ForConnect -AdbPath $AdbPath -TimeoutSeconds $TimeoutSeconds)
    }

    return @()
}

function Ensure-AdbWifiPyInstalled {
    & py -m pip show adb-wifi-py | Out-Null
    if ($LASTEXITCODE -eq 0) {
        return
    }

    & py -m pip install --user -U adb-wifi-py
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to install adb-wifi-py."
    }
}

function Start-BackgroundAdbWifiPairing {
    param(
        [string]$WorkingDirectory,
        [string]$PrimaryAdbDirectory,
        [string]$SecondaryAdbDirectory
    )

    $cmdScript = @"
@echo off
chcp 65001>nul
set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8
set PATH=$PrimaryAdbDirectory;$SecondaryAdbDirectory;%PATH%
title ADB Wireless QR Pair Helper
py -m adb_wifi_py
"@

    $cmdPath = Join-Path $env:TEMP 'adb-wifi-pair-helper.cmd'
    Set-Content -LiteralPath $cmdPath -Value $cmdScript -Encoding ASCII

    return Start-Process `
        -FilePath 'cmd.exe' `
        -ArgumentList @('/c', 'start', '""', "`"$cmdPath`"") `
        -WorkingDirectory $WorkingDirectory `
        -PassThru
}

function Wait-ForPairingAndConnect {
    param(
        [string]$AdbPath,
        [int]$TimeoutSeconds
    )

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)

    do {
        $connected = Ensure-ExistingWirelessConnection -AdbPath $AdbPath -TimeoutSeconds 4
        if ($connected) {
            return $connected
        }

        Start-Sleep -Seconds 2
    } while ((Get-Date) -lt $deadline)

    return @()
}

try {
    $primaryAdb = Resolve-AdbPath -Path $PrimaryAdbPath
    $secondaryAdb = Resolve-AdbPath -Path $SecondaryAdbPath
    $adbPaths = @($primaryAdb, $secondaryAdb)

    Start-AdbServer -Paths $adbPaths

    Write-Host ''
    Write-Host '============================================================' -ForegroundColor Cyan
    Write-Host ' ADB Wireless Smart Connect' -ForegroundColor Cyan
    Write-Host '============================================================' -ForegroundColor Cyan
    Write-Host "Primary ADB   : $primaryAdb"
    Write-Host "Secondary ADB : $secondaryAdb"
    Write-Host ''

    Write-Host 'Step 1: trying direct connect for devices that are already paired...' -ForegroundColor Yellow
    $existing = Ensure-ExistingWirelessConnection -AdbPath $primaryAdb -TimeoutSeconds $ConnectTimeoutSeconds

    if ($existing) {
        Write-Host 'Wireless device connected without QR:' -ForegroundColor Green
        $existing | ForEach-Object { Write-Host "  $_" }
        exit 0
    }

    Write-Host 'No existing wireless device became available.' -ForegroundColor Yellow
    Write-Host ''
    Write-Host 'Step 2: starting QR pairing helper.' -ForegroundColor Yellow
    Write-Host 'On your phone:' -ForegroundColor Yellow
    Write-Host '  Settings > Developer options > Wireless debugging > Pair device with QR code'
    Write-Host ''

    Ensure-AdbWifiPyInstalled
    [void](Start-BackgroundAdbWifiPairing `
        -WorkingDirectory $PSScriptRoot `
        -PrimaryAdbDirectory ([System.IO.Path]::GetDirectoryName($primaryAdb)) `
        -SecondaryAdbDirectory ([System.IO.Path]::GetDirectoryName($secondaryAdb)))

    $connected = Wait-ForPairingAndConnect -AdbPath $primaryAdb -TimeoutSeconds $PairingTimeoutSeconds
    if ($connected) {
        Write-Host ''
        Write-Host 'Wireless device connected:' -ForegroundColor Green
        $connected | ForEach-Object { Write-Host "  $_" }
        exit 0
    }

    throw "No wireless device connected. If the device is already shown under Paired devices on the phone, toggle Wireless debugging off/on and run again."
} catch {
    Write-Error $_.Exception.Message
    exit 1
}
