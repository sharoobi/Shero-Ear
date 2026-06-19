param(
    [string[]]$KnownEndpoints = @(),
    [string]$AdbPath = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe",
    [string]$KnownEndpointsFile = "$PSScriptRoot\adb-known-endpoints.txt",
    [switch]$ApplyReverse8080
)

$ErrorActionPreference = 'Stop'

function Get-AdbPath {
    param([string]$Candidate)

    if ($Candidate -and (Test-Path -LiteralPath $Candidate)) {
        return (Resolve-Path -LiteralPath $Candidate).Path
    }

    $fallbacks = @(
        "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe",
        "C:\LDPlayer\LDPlayer9\adb.exe",
        "C:\Program Files (x86)\APK Editor Studio\tools\adb.exe"
    )

    foreach ($path in $fallbacks) {
        if ($path -and (Test-Path -LiteralPath $path)) {
            return (Resolve-Path -LiteralPath $path).Path
        }
    }

    throw "adb.exe was not found."
}

function Get-KnownEndpoints {
    param(
        [string[]]$InlineEndpoints,
        [string]$FilePath
    )

    $items = New-Object System.Collections.Generic.List[string]
    foreach ($item in $InlineEndpoints) {
        if (-not [string]::IsNullOrWhiteSpace($item)) {
            $items.Add($item.Trim())
        }
    }

    if (Test-Path -LiteralPath $FilePath) {
        foreach ($line in [System.IO.File]::ReadAllLines($FilePath)) {
            $trimmed = $line.Trim()
            if ($trimmed -and -not $trimmed.StartsWith('#')) {
                $items.Add($trimmed)
            }
        }
    }

    return $items | Select-Object -Unique
}

function Get-MdnsEndpoints {
    param([string]$ResolvedAdbPath)

    $mdnsOutput = & $ResolvedAdbPath mdns services 2>$null
    if (-not $mdnsOutput) {
        return @()
    }

    $matches = [regex]::Matches(($mdnsOutput -join [Environment]::NewLine), '\b\d{1,3}(?:\.\d{1,3}){3}:\d+\b')
    return $matches.Value | Select-Object -Unique
}

function Invoke-AdbConnect {
    param(
        [string]$ResolvedAdbPath,
        [string[]]$Endpoints
    )

    $results = New-Object System.Collections.Generic.List[string]
    foreach ($endpoint in $Endpoints) {
        try {
            $output = & $ResolvedAdbPath connect $endpoint 2>&1
            $text = ($output | Out-String).Trim()
            if ($text) {
                $results.Add("[$endpoint] $text")
            }
        } catch {
            $results.Add("[$endpoint] $($_.Exception.Message)")
        }
    }
    return $results
}

function Get-WirelessDevices {
    param([string]$ResolvedAdbPath)

    $lines = & $ResolvedAdbPath devices
    return $lines |
        Where-Object { $_ -match '^\d{1,3}(?:\.\d{1,3}){3}:\d+\s+device$' } |
        ForEach-Object { ($_ -split '\s+')[0] }
}

function Apply-ReversePorts {
    param(
        [string]$ResolvedAdbPath,
        [string[]]$Serials
    )

    foreach ($serial in $Serials) {
        & $ResolvedAdbPath -s $serial reverse tcp:8080 tcp:8080 | Out-Null
    }
}

$resolvedAdbPath = Get-AdbPath -Candidate $AdbPath
& $resolvedAdbPath start-server | Out-Null

$endpoints = @(
    (Get-KnownEndpoints -InlineEndpoints $KnownEndpoints -FilePath $KnownEndpointsFile)
    (Get-MdnsEndpoints -ResolvedAdbPath $resolvedAdbPath)
) | Where-Object { $_ } | Select-Object -Unique

$results = Invoke-AdbConnect -ResolvedAdbPath $resolvedAdbPath -Endpoints $endpoints
$wirelessDevices = Get-WirelessDevices -ResolvedAdbPath $resolvedAdbPath

if ($ApplyReverse8080) {
    Apply-ReversePorts -ResolvedAdbPath $resolvedAdbPath -Serials $wirelessDevices
}

Write-Host "ADB path: $resolvedAdbPath"
Write-Host "Endpoints checked: $($endpoints -join ', ')"
foreach ($line in $results) {
    Write-Host $line
}
Write-Host "Wireless devices: $($wirelessDevices -join ', ')"
