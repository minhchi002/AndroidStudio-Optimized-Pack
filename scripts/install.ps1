param(
    [switch]$NonInteractive,
    [switch]$SkipTheme,
    [switch]$SkipUsbFix,
    [string]$AppDataOverride,
    [string]$UserHomeOverride
)

$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PackageRoot = Split-Path -Parent $ScriptDir
$ConfigsDir = Join-Path $PackageRoot 'configs'
$ThemeZip = Join-Path $PackageRoot 'theme\hydro-live-theme-v5.2.0.zip'
$IsSandboxTest = -not [string]::IsNullOrWhiteSpace($AppDataOverride)

$Utf8NoBom = New-Object System.Text.UTF8Encoding $false

function Write-Utf8NoBom {
    param([string]$Path, [string]$Text)
    $parent = Split-Path -Parent $Path
    if ($parent -and -not (Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($Path, $Text, $Utf8NoBom)
}

function Backup-Once {
    param([string]$TargetPath, [string]$BackupDir, [string]$RelativeName)
    if (-not (Test-Path $BackupDir)) {
        New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
    }
    $bakFile = Join-Path $BackupDir $RelativeName
    $sentinel = Join-Path $BackupDir "$RelativeName.absent"
    $bakParent = Split-Path -Parent $bakFile
    if ($bakParent -and -not (Test-Path $bakParent)) {
        New-Item -ItemType Directory -Path $bakParent -Force | Out-Null
    }
    if ((Test-Path $bakFile) -or (Test-Path $sentinel)) {
        return
    }
    if (Test-Path $TargetPath) {
        Copy-Item -Path $TargetPath -Destination $bakFile -Force
    } else {
        Write-Utf8NoBom -Path $sentinel -Text 'absent'
    }
}

function Ask-YesNo {
    param([string]$Prompt, [bool]$DefaultYes = $true)
    if ($NonInteractive) { return $DefaultYes }
    $ans = Read-Host $Prompt
    if ([string]::IsNullOrWhiteSpace($ans)) { return $DefaultYes }
    return ($ans.Trim() -match '^(y|yes|co|1)$')
}

function Get-HardwareProfile {
    $ramGB = 8.0
    try {
        $kb = [double](Get-CimInstance Win32_OperatingSystem).TotalVisibleMemorySize
        if ($kb -gt 0) { $ramGB = [math]::Round($kb / 1048576.0, 1) }
    } catch {}
    $cores = [Math]::Max(2, [Environment]::ProcessorCount)
    $workers = [Math]::Min(6, [Math]::Max(2, [int][Math]::Floor($cores / 2)))

    if ($ramGB -le 10.0) {
        return @{
            RamGB = $ramGB; Cores = $cores; Tier = '8 GB (Toi uu tiet kiem RAM)'
            StudioXmx = '1152m'; DirectMem = '448m'; PageCache = '100'
            IndexerThreads = 2; ScannerThreads = 2; ForkJoin = 3; Coroutines = 4
            GradleXmx = '768m'; Metaspace = '384m'; KotlinXmx = '512m'; Workers = [Math]::Min(2, $workers)
        }
    } elseif ($ramGB -le 18.0) {
        return @{
            RamGB = $ramGB; Cores = $cores; Tier = '12-16 GB (Can bang hieu nang & RAM)'
            StudioXmx = '1536m'; DirectMem = '512m'; PageCache = '150'
            IndexerThreads = 3; ScannerThreads = 3; ForkJoin = 4; Coroutines = 6
            GradleXmx = '1280m'; Metaspace = '512m'; KotlinXmx = '768m'; Workers = [Math]::Min(4, $workers)
        }
    } else {
        return @{
            RamGB = $ramGB; Cores = $cores; Tier = '24+ GB (Hieu nang toi da)'
            StudioXmx = '2048m'; DirectMem = '512m'; PageCache = '200'
            IndexerThreads = 4; ScannerThreads = 4; ForkJoin = 6; Coroutines = 8
            GradleXmx = '1792m'; Metaspace = '512m'; KotlinXmx = '1024m'; Workers = $workers
        }
    }
}

Write-Host '============================================================' -ForegroundColor Cyan
Write-Host '  Android Studio Optimized Pack (RAM + Build + Mirroring)' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ''

if (-not $IsSandboxTest) {
    $studioProcs = Get-Process -Name 'studio64', 'studio' -ErrorAction SilentlyContinue
    if ($studioProcs) {
        Write-Host '[CANH BAO] Android Studio dang mo! Vui long DONG Android Studio truoc khi cai.' -ForegroundColor Yellow
        exit 1
    }
    Get-Process -Name 'AntigravityVideoOverlay', 'HydroVideoOverlay' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}

$AppDataRoot = if ($IsSandboxTest) { $AppDataOverride } else { $env:APPDATA }
$UserHome = if (-not [string]::IsNullOrWhiteSpace($UserHomeOverride)) { $UserHomeOverride } else { $env:USERPROFILE }
$GoogleAppData = Join-Path $AppDataRoot 'Google'

$StudioDirs = @()
if (Test-Path $GoogleAppData) {
    $StudioDirs += Get-ChildItem -Path $GoogleAppData -Directory -Filter 'AndroidStudio*' |
        Sort-Object LastWriteTime -Descending
}

if ($StudioDirs.Count -eq 0) {
    Write-Host "[LOI] Khong tim thay thu muc cau hinh Android Studio trong: $GoogleAppData" -ForegroundColor Red
    Write-Host '      Hay cai dat Android Studio chinh thuc va mo len it nhat 1 lan truoc.' -ForegroundColor Yellow
    exit 1
}

$hw = Get-HardwareProfile
Write-Host ("Phan cung phat hien : {0} GB RAM | {1} luong CPU" -f $hw.RamGB, $hw.Cores) -ForegroundColor Green
Write-Host ("Che do tu dong chon : {0}" -f $hw.Tier) -ForegroundColor Green
Write-Host ("Studio Xmx={0}, DirectMemory={1}, Gradle Xmx={2}, Workers={3}" -f $hw.StudioXmx, $hw.DirectMem, $hw.GradleXmx, $hw.Workers) -ForegroundColor DarkCyan
Write-Host ''

$InstallTheme = $false
if (-not $SkipTheme -and (Test-Path $ThemeZip)) {
    $InstallTheme = Ask-YesNo 'Cai them Hydro Live Theme v5.2.0 (giao dien toi + Video GPU 0% CPU)? [Y/n]' $true
}

$ApplyUsbFix = $false
if (-not $SkipUsbFix -and -not $IsSandboxTest) {
    $ApplyUsbFix = Ask-YesNo 'Tat Windows USB Selective Suspend de giam rot ket noi ADB dien thoai? [Y/n]' $true
}

# 1. Build scaled VM options and Gradle properties from templates
$vmTemplate = [System.IO.File]::ReadAllText((Join-Path $ConfigsDir 'studio64.exe.vmoptions'))
$vmText = $vmTemplate `
    -replace '-Xmx\d+m', "-Xmx$($hw.StudioXmx)" `
    -replace '-XX:MaxDirectMemorySize=\d+m', "-XX:MaxDirectMemorySize=$($hw.DirectMem)" `
    -replace '-Dfile-page-cache\.cache-capacity-mb=\d+', "-Dfile-page-cache.cache-capacity-mb=$($hw.PageCache)" `
    -replace '-Dcaches\.indexerThreadsCount=\d+', "-Dcaches.indexerThreadsCount=$($hw.IndexerThreads)" `
    -replace '-Dcaches\.scanningThreadsCount=\d+', "-Dcaches.scanningThreadsCount=$($hw.ScannerThreads)" `
    -replace '-Djava\.util\.concurrent\.ForkJoinPool\.common\.parallelism=\d+', "-Djava.util.concurrent.ForkJoinPool.common.parallelism=$($hw.ForkJoin)" `
    -replace '-Dkotlinx\.coroutines\.scheduler\.core\.pool\.size=\d+', "-Dkotlinx.coroutines.scheduler.core.pool.size=$($hw.Coroutines)"

$gradleTemplate = [System.IO.File]::ReadAllText((Join-Path $ConfigsDir 'gradle.properties'))
$gradleLines = $gradleTemplate -split "`r?`n" | ForEach-Object {
    if ($_ -match '^org\.gradle\.jvmargs=') {
        ($_ -replace '-Xmx\d+m', "-Xmx$($hw.GradleXmx)") -replace '-XX:MaxMetaspaceSize=\d+m', "-XX:MaxMetaspaceSize=$($hw.Metaspace)"
    } elseif ($_ -match '^org\.gradle\.workers\.max=') {
        "org.gradle.workers.max=$($hw.Workers)"
    } elseif ($_ -match '^kotlin\.daemon\.jvmargs=') {
        $_ -replace '-Xmx\d+m', "-Xmx$($hw.KotlinXmx)"
    } else {
        $_
    }
}
$gradleText = ($gradleLines -join "`r`n").TrimEnd() + "`r`n"

$packDisabled = @(Get-Content (Join-Path $ConfigsDir 'disabled_plugins.txt') |
    ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
$mirrorXmlText = [System.IO.File]::ReadAllText((Join-Path $ConfigsDir 'device.mirroring.xml'))

# 2. Apply to each detected Android Studio config folder
foreach ($dir in $StudioDirs) {
    $backupDir = Join-Path $dir.FullName '.optimized_pack_backup'
    $vmDest = Join-Path $dir.FullName 'studio64.exe.vmoptions'
    $disabledDest = Join-Path $dir.FullName 'disabled_plugins.txt'
    $mirrorDest = Join-Path $dir.FullName 'options\device.mirroring.xml'
    $editorDest = Join-Path $dir.FullName 'options\editor.xml'

    Backup-Once -TargetPath $vmDest -BackupDir $backupDir -RelativeName 'studio64.exe.vmoptions'
    Backup-Once -TargetPath $disabledDest -BackupDir $backupDir -RelativeName 'disabled_plugins.txt'
    Backup-Once -TargetPath $mirrorDest -BackupDir $backupDir -RelativeName 'options\device.mirroring.xml'
    Backup-Once -TargetPath $editorDest -BackupDir $backupDir -RelativeName 'options\editor.xml'

    Write-Utf8NoBom -Path $vmDest -Text $vmText

    $existingDisabled = @()
    if (Test-Path $disabledDest) {
        $existingDisabled = @(Get-Content $disabledDest | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
    }
    $mergedDisabled = @($existingDisabled + $packDisabled) | Select-Object -Unique
    Write-Utf8NoBom -Path $disabledDest -Text (($mergedDisabled -join "`r`n") + "`r`n")

    Write-Utf8NoBom -Path $mirrorDest -Text $mirrorXmlText

    if ($InstallTheme) {
        $pluginsDir = Join-Path $dir.FullName 'plugins'
        $legacyPluginRoot = Join-Path $pluginsDir 'antigravity-custom-theme'
        $pluginRoot = Join-Path $pluginsDir 'hydro-live-theme'
        if (-not (Test-Path $pluginsDir)) {
            New-Item -ItemType Directory -Path $pluginsDir -Force | Out-Null
        }
        if (Test-Path $legacyPluginRoot) {
            Remove-Item -Path $legacyPluginRoot -Recurse -Force
        }
        if (Test-Path $pluginRoot) {
            Remove-Item -Path $pluginRoot -Recurse -Force
        }
        Expand-Archive -Path $ThemeZip -DestinationPath $pluginsDir -Force
        Write-Utf8NoBom -Path (Join-Path $backupDir 'installed_theme.txt') -Text '1'

        if (-not $IsSandboxTest) {
            $overlayExe = Join-Path $pluginRoot 'bin\HydroVideoOverlay.exe'
            if (Test-Path $overlayExe) {
                try {
                    $gpuReg = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
                    if (-not (Test-Path $gpuReg)) { New-Item -Path $gpuReg -Force | Out-Null }
                    Set-ItemProperty -Path $gpuReg -Name $overlayExe -Value 'GpuPreference=1;' -Type String -Force
                } catch {}
            }
        }

        if (Test-Path $editorDest) {
            $xmlText = [System.IO.File]::ReadAllText($editorDest)
            if ($xmlText -notmatch 'SHOW_STICKY_LINES' -and $xmlText -match '<component name="EditorSettings">') {
                $xmlText = $xmlText -replace '(<component name="EditorSettings">)', "`$1`r`n    <option name=`"SHOW_STICKY_LINES`" value=`"false`" />"
                Write-Utf8NoBom -Path $editorDest -Text $xmlText
            }
        }
    }

    Write-Host "[OK] Da ap dung cau hinh vao: $($dir.Name)" -ForegroundColor Green
}

# 3. Apply global Gradle properties
$gradleDir = Join-Path $UserHome '.gradle'
$gradleBackupDir = Join-Path $gradleDir '.optimized_pack_backup'
$gradleDest = Join-Path $gradleDir 'gradle.properties'
Backup-Once -TargetPath $gradleDest -BackupDir $gradleBackupDir -RelativeName 'gradle.properties'
Write-Utf8NoBom -Path $gradleDest -Text $gradleText
Write-Host "[OK] Da cap nhat global Gradle: $gradleDest" -ForegroundColor Green

# 4. Disable Windows USB Selective Suspend if requested
if ($ApplyUsbFix) {
    try {
        $sub = '2a737441-1930-4402-8d77-b2bebba308a3'
        $set = '48e6b7a6-50f5-4782-a5d4-53bb8f07e226'
        $qOut = (powercfg /query SCHEME_CURRENT $sub $set) -join "`n"
        $acPrev = if ($qOut -match 'Current AC Power Setting Index:\s*0x([0-9a-fA-F]+)') { [Convert]::ToInt32($Matches[1], 16) } else { 1 }
        $dcPrev = if ($qOut -match 'Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)') { [Convert]::ToInt32($Matches[1], 16) } else { 1 }

        $usbBakFile = Join-Path $gradleBackupDir 'usb_suspend.json'
        if (-not (Test-Path $usbBakFile)) {
            $json = @{ ac = $acPrev; dc = $dcPrev } | ConvertTo-Json -Compress
            Write-Utf8NoBom -Path $usbBakFile -Text $json
        }

        powercfg /setacvalueindex SCHEME_CURRENT $sub $set 0 | Out-Null
        powercfg /setdcvalueindex SCHEME_CURRENT $sub $set 0 | Out-Null
        powercfg /setactive SCHEME_CURRENT | Out-Null
        Write-Host '[OK] Da tat USB Selective Suspend (AC/DC = 0) de giam rot ADB.' -ForegroundColor Green
    } catch {
        Write-Host "[CANH BAO] Khong the doi USB Selective Suspend: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

Write-Host ''
Write-Host '============================================================' -ForegroundColor Green
Write-Host '  CAI DAT HOAN TAT! Hay mo lai Android Studio de trai nghiem.' -ForegroundColor Green
Write-Host '  - Neu muon quay ve nhu cu bat ky luc nao, chay UNINSTALL.bat' -ForegroundColor White
Write-Host '  - Khuyen nghi tren dien thoai: bat Stay awake (Developer options)' -ForegroundColor White
Write-Host '============================================================' -ForegroundColor Green
