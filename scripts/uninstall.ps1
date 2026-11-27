param(
    [switch]$NonInteractive,
    [string]$AppDataOverride,
    [string]$UserHomeOverride
)

$ErrorActionPreference = 'Stop'
$IsSandboxTest = -not [string]::IsNullOrWhiteSpace($AppDataOverride)

function Restore-FromBackup {
    param([string]$TargetPath, [string]$BackupDir, [string]$RelativeName)
    $bakFile = Join-Path $BackupDir $RelativeName
    $sentinel = Join-Path $BackupDir "$RelativeName.absent"
    if (Test-Path $bakFile) {
        $parent = Split-Path -Parent $TargetPath
        if ($parent -and -not (Test-Path $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
        Copy-Item -Path $bakFile -Destination $TargetPath -Force
        Remove-Item -Path $bakFile -Force
        return 'restored'
    } elseif (Test-Path $sentinel) {
        if (Test-Path $TargetPath) {
            Remove-Item -Path $TargetPath -Force
        }
        Remove-Item -Path $sentinel -Force
        return 'removed'
    }
    return 'none'
}

Write-Host '============================================================' -ForegroundColor Yellow
Write-Host '  Go cai dat Android Studio Optimized Pack' -ForegroundColor Yellow
Write-Host '============================================================' -ForegroundColor Yellow
Write-Host ''

if (-not $IsSandboxTest) {
    $studioProcs = Get-Process -Name 'studio64', 'studio' -ErrorAction SilentlyContinue
    if ($studioProcs) {
        Write-Host '[CANH BAO] Hay DONG Android Studio truoc khi go cai dat!' -ForegroundColor Red
        exit 1
    }
    Get-Process -Name 'AntigravityVideoOverlay', 'HydroVideoOverlay' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}

$AppDataRoot = if ($IsSandboxTest) { $AppDataOverride } else { $env:APPDATA }
$UserHome = if (-not [string]::IsNullOrWhiteSpace($UserHomeOverride)) { $UserHomeOverride } else { $env:USERPROFILE }
$GoogleAppData = Join-Path $AppDataRoot 'Google'

if (Test-Path $GoogleAppData) {
    $StudioDirs = Get-ChildItem -Path $GoogleAppData -Directory -Filter 'AndroidStudio*'
    foreach ($dir in $StudioDirs) {
        $backupDir = Join-Path $dir.FullName '.optimized_pack_backup'
        if (-not (Test-Path $backupDir)) { continue }

        Restore-FromBackup -TargetPath (Join-Path $dir.FullName 'studio64.exe.vmoptions') -BackupDir $backupDir -RelativeName 'studio64.exe.vmoptions' | Out-Null
        Restore-FromBackup -TargetPath (Join-Path $dir.FullName 'disabled_plugins.txt') -BackupDir $backupDir -RelativeName 'disabled_plugins.txt' | Out-Null
        Restore-FromBackup -TargetPath (Join-Path $dir.FullName 'options\device.mirroring.xml') -BackupDir $backupDir -RelativeName 'options\device.mirroring.xml' | Out-Null
        Restore-FromBackup -TargetPath (Join-Path $dir.FullName 'options\editor.xml') -BackupDir $backupDir -RelativeName 'options\editor.xml' | Out-Null

        $themeMarker = Join-Path $backupDir 'installed_theme.txt'
        if (Test-Path $themeMarker) {
            foreach ($folderName in @('hydro-live-theme', 'antigravity-custom-theme')) {
                $pluginRoot = Join-Path $dir.FullName "plugins\$folderName"
                if (-not $IsSandboxTest) {
                    foreach ($exeName in @('HydroVideoOverlay.exe', 'AntigravityVideoOverlay.exe')) {
                        $overlayExe = Join-Path $pluginRoot "bin\$exeName"
                        try {
                            $gpuReg = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
                            if (Test-Path $gpuReg) {
                                Remove-ItemProperty -Path $gpuReg -Name $overlayExe -ErrorAction SilentlyContinue
                            }
                        } catch {}
                    }
                }
                if (Test-Path $pluginRoot) {
                    Remove-Item -Path $pluginRoot -Recurse -Force
                }
            }
            Remove-Item -Path $themeMarker -Force
        }

        Remove-Item -Path $backupDir -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "[OK] Da khoi phuc cau hinh goc cho: $($dir.Name)" -ForegroundColor Green
    }
}

$gradleDir = Join-Path $UserHome '.gradle'
$gradleBackupDir = Join-Path $gradleDir '.optimized_pack_backup'
if (Test-Path $gradleBackupDir) {
    $res = Restore-FromBackup -TargetPath (Join-Path $gradleDir 'gradle.properties') -BackupDir $gradleBackupDir -RelativeName 'gradle.properties'
    if ($res -ne 'none') {
        Write-Host "[OK] Da khoi phuc global Gradle ($res)." -ForegroundColor Green
    }

    $usbBakFile = Join-Path $gradleBackupDir 'usb_suspend.json'
    if ((Test-Path $usbBakFile) -and -not $IsSandboxTest) {
        try {
            $prev = Get-Content $usbBakFile -Raw | ConvertFrom-Json
            $sub = '2a737441-1930-4402-8d77-b2bebba308a3'
            $set = '48e6b7a6-50f5-4782-a5d4-53bb8f07e226'
            powercfg /setacvalueindex SCHEME_CURRENT $sub $set ([int]$prev.ac) | Out-Null
            powercfg /setdcvalueindex SCHEME_CURRENT $sub $set ([int]$prev.dc) | Out-Null
            powercfg /setactive SCHEME_CURRENT | Out-Null
            Write-Host '[OK] Da khoi phuc USB Selective Suspend ve trang thai truoc do.' -ForegroundColor Green
        } catch {}
        Remove-Item -Path $usbBakFile -Force
    }

    Remove-Item -Path $gradleBackupDir -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host '[XONG] Da khoi phuc Android Studio ve trang thai ban dau.' -ForegroundColor Green
