<#
.SYNOPSIS
    Instalátor sady CustomMonitor pro Rainmeter 5.0 + tapet Antigravity (Windows 11).
.DESCRIPTION
    Zkopíruje skiny CustomMonitor do složky Rainmeteru, zajistí UTF-8 BOM kódování,
    volitelně automaticky doplní názvy vašeho CPU/GPU/RAM do Variables.inc a nastaví tapety.
.EXAMPLE
    .\install.ps1
    .\install.ps1 -ApplyWallpapers -AutoDetectHardware
#>
[CmdletBinding()]
param(
    [switch]$ApplyWallpapers,
    [switch]$UseLowerLockScreen,
    [switch]$AutoDetectHardware
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$docs = [Environment]::GetFolderPath('MyDocuments')
$rmSkinsRoot = Join-Path $docs 'Rainmeter\Skins'
$targetSkin = Join-Path $rmSkinsRoot 'CustomMonitor'

Write-Host "=== Instalace CustomMonitor pro Rainmeter ===" -ForegroundColor Cyan

if (-not (Test-Path $rmSkinsRoot)) {
    New-Item -ItemType Directory -Force -Path $rmSkinsRoot | Out-Null
}

New-Item -ItemType Directory -Force -Path $targetSkin | Out-Null
Copy-Item -Path (Join-Path $root 'skins\CustomMonitor\*') -Destination $targetSkin -Recurse -Force

# Volitelná autodetekce hardwaru pro jiné PC
if ($AutoDetectHardware) {
    Write-Host "Detekuji hardware (CPU, GPU, RAM)..." -ForegroundColor DarkCyan
    $varFile = Join-Path $targetSkin '@Resources\Variables.inc'
    $txt = [System.IO.File]::ReadAllText($varFile, [System.Text.Encoding]::UTF8)

    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    if ($cpu) {
        $cpuName = ($cpu.Name -replace '\s+w/.*$', '' -replace '\(R\)|\(TM\)', '' -replace '\s+', ' ').Trim()
        $cpuLine = "CPUInfo=$cpuName · $($cpu.NumberOfCores) jader / $($cpu.NumberOfLogicalProcessors) vláken"
        $txt = [regex]::Replace($txt, '(?m)^CPUInfo=.*$', $cpuLine)
    }

    $gpu = Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch 'Basic Display' } | Select-Object -First 1
    if ($gpu) {
        $gpuName = ($gpu.Name -replace '\(TM\)|\(R\)|Graphics', '' -replace '\s+', ' ').Trim()
        $txt = [regex]::Replace($txt, '(?m)^GPUName=.*$', "GPUName=$gpuName")
    }

    $mem = Get-CimInstance Win32_PhysicalMemory | Select-Object -First 1
    if ($mem -and $mem.ConfiguredClockSpeed) {
        $memType = switch ($mem.SMBIOSMemoryType) {
            26 { 'DDR4' }
            34 { 'DDR5' }
            35 { 'LPDDR5X' }
            default { 'RAM' }
        }
        $txt = [regex]::Replace($txt, '(?m)^RAMInfo=.*$', "RAMInfo=$memType $($mem.ConfiguredClockSpeed) MHz")
    }

    $utf8Bom = New-Object System.Text.UTF8Encoding($true)
    [System.IO.File]::WriteAllText($varFile, $txt, $utf8Bom)
}

# Ověření UTF-8 BOM na všech .ini / .inc souborech kvůli české diakritice
$utf8Bom = New-Object System.Text.UTF8Encoding($true)
Get-ChildItem -Path $targetSkin -Recurse -Include *.ini, *.inc | ForEach-Object {
    $c = [System.IO.File]::ReadAllText($_.FullName, [System.Text.Encoding]::UTF8)
    [System.IO.File]::WriteAllText($_.FullName, $c, $utf8Bom)
}

Write-Host "Skiny nainstalovány do: $targetSkin" -ForegroundColor Green

# Kontrola Antigravity CLI (agy)
$agyPaths = @(
    (Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe'),
    (Join-Path $env:USERPROFILE '.local\bin\agy.exe')
)
$hasAgy = ($agyPaths | Where-Object { Test-Path $_ }) -or (Get-Command agy -ErrorAction SilentlyContinue)
if (-not $hasAgy) {
    Write-Host "Tip: Pro zobrazení živých limitů Antigravity nainstalujte oficiální CLI:" -ForegroundColor Yellow
    Write-Host "     irm https://antigravity.google/cli/install.ps1 | iex" -ForegroundColor Gray
}

# Volitelné nastavení tapet (plocha + zamykací obrazovka)
if ($ApplyWallpapers) {
    $picDir = [Environment]::GetFolderPath('MyPictures')
    $wpDesk = Join-Path $picDir 'Antigravity_Wallpaper.png'
    $lockName = if ($UseLowerLockScreen) { 'Antigravity_LockScreen_lower.png' } else { 'Antigravity_LockScreen.png' }
    $wpLock = Join-Path $picDir $lockName

    Copy-Item -Path (Join-Path $root 'wallpapers\Antigravity_Wallpaper.png') -Destination $wpDesk -Force
    Copy-Item -Path (Join-Path $root "wallpapers\$lockName") -Destination $wpLock -Force

    Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name JPEGImportQuality -Value 100 -Type DWord
    Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name WallpaperStyle -Value '10'
    Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name TileWallpaper -Value '0'

    Add-Type @"
using System;
using System.Runtime.InteropServices;
public class DesktopWallpaperHelper {
    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@
    [DesktopWallpaperHelper]::SystemParametersInfo(0x0014, 0, $wpDesk, 0x01 -bor 0x02) | Out-Null
    Write-Host "Tapeta plochy nastavena: $wpDesk" -ForegroundColor Green

    try {
        [Windows.System.UserProfile.LockScreen, Windows.System.UserProfile, ContentType = WindowsRuntime] | Out-Null
        [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime] | Out-Null
        Add-Type -AssemblyName System.Runtime.WindowsRuntime

        $asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
            $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
        })[0]
        $asTaskAction = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
            $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncAction'
        })[0]

        $fileTask = $asTaskGeneric.MakeGenericMethod([Windows.Storage.StorageFile]).Invoke($null, @([Windows.Storage.StorageFile]::GetFileFromPathAsync($wpLock)))
        $fileTask.Wait(-1) | Out-Null
        $setTask = $asTaskAction.Invoke($null, @([Windows.System.UserProfile.LockScreen]::SetImageFileAsync($fileTask.Result)))
        $setTask.Wait(-1) | Out-Null

        $cdm = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
        if (Test-Path $cdm) {
            Set-ItemProperty -Path $cdm -Name RotatingLockScreenEnabled -Value 0 -Type DWord -ErrorAction SilentlyContinue
        }
        Write-Host "Tapeta zamykací obrazovky nastavena: $wpLock" -ForegroundColor Green
    } catch {
        Write-Warning "Nepodařilo se automaticky nastavit zamykací obrazovku: $($_.Exception.Message)"
    }
}

# Obnovení a aktivace v Rainmeteru
$rmExe = @('C:\Program Files\Rainmeter\Rainmeter.exe', 'C:\Program Files (x86)\Rainmeter\Rainmeter.exe') |
    Where-Object { Test-Path $_ } | Select-Object -First 1

if ($rmExe) {
    Write-Host "Obnovuji Rainmeter a aktivuji CustomMonitor\Dashboard..." -ForegroundColor Cyan
    & $rmExe !RefreshApp
    Start-Sleep -Seconds 2
    & $rmExe !ActivateConfig "CustomMonitor\Dashboard" "Dashboard.ini"
    Start-Sleep -Seconds 1
    & $rmExe !Move 0 0 "CustomMonitor\Dashboard"
    Write-Host "Hotovo! Panel je aktivní na levém okraji plochy." -ForegroundColor Green
} else {
    Write-Host "Rainmeter nebyl nalezen v Program Files. Nainstalujte Rainmeter 5.0+ a načtěte CustomMonitor\Dashboard." -ForegroundColor Yellow
}
