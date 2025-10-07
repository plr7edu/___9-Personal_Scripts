#Requires -RunAsAdministrator

<#
.SYNOPSIS
    Creates 7z SFX archives for Firefox, Librewolf, Brave, and Joplin profile data
.DESCRIPTION
    Automatically locates and archives application profile data into self-extracting executables
#>

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host ""
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Red
    Write-Host "  ERROR: Administrator privileges required" -ForegroundColor Red
    Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Please right-click this script and select 'Run as Administrator'" -ForegroundColor Yellow
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

# Configuration
$7zipPath = "C:\Program Files\7-Zip\7z.exe"
# Get the directory where the script is located
$currentPath = $PSScriptRoot
if ([string]::IsNullOrEmpty($currentPath)) {
    # Fallback to current directory if PSScriptRoot is not available
    $currentPath = (Get-Location).Path
}

# Clear screen and display header
Clear-Host
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  Application Profile Backup Tool" -ForegroundColor Cyan
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Verify 7-Zip installation
if (-not (Test-Path -Path $7zipPath -PathType Leaf)) {
    Write-Host "✗ ERROR: 7-Zip not found at: $7zipPath" -ForegroundColor Red
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "✓ 7-Zip found" -ForegroundColor Green
Write-Host ""

# Kill running applications
Write-Host "Closing applications..." -ForegroundColor Yellow
$processesToKill = @("firefox", "librewolf", "brave", "joplin")
$killedProcesses = @()

foreach ($processName in $processesToKill) {
    $processes = Get-Process -Name $processName -ErrorAction SilentlyContinue
    if ($processes) {
        foreach ($proc in $processes) {
            try {
                Stop-Process -Id $proc.Id -Force -ErrorAction Stop
                if (-not ($killedProcesses -contains $processName)) {
                    $killedProcesses += $processName
                }
            } catch {
                Write-Host "  ⚠ Could not close $processName" -ForegroundColor Yellow
            }
        }
    }
}

if ($killedProcesses.Count -gt 0) {
    foreach ($killed in $killedProcesses) {
        Write-Host "  ✓ Closed: $killed" -ForegroundColor Gray
    }
    Start-Sleep -Seconds 2
} else {
    Write-Host "  ✓ No applications running" -ForegroundColor Gray
}

Write-Host ""

# Create folder structure
$folders = @("Firefox", "Librewolf", "Brave", "Joplin")
Write-Host "Creating folder structure..." -ForegroundColor Yellow

foreach ($folder in $folders) {
    $folderPath = Join-Path -Path $currentPath -ChildPath $folder
    if (-not (Test-Path -Path $folderPath -PathType Container)) {
        New-Item -ItemType Directory -Path $folderPath -Force | Out-Null
        Write-Host "  ✓ Created: $folder" -ForegroundColor Gray
    } else {
        Write-Host "  ✓ Exists: $folder" -ForegroundColor Gray
    }
}

Write-Host ""

# Function to find path with wildcard
function Find-ProfilePath {
    param(
        [string]$PathTemplate,
        [string[]]$WildcardPatterns
    )
    
    # Expand environment variables
    $expandedPath = [Environment]::ExpandEnvironmentVariables($PathTemplate)
    
    # Split path into parts
    $pathParts = $expandedPath -split '\\'
    $resolvedPath = ""
    
    for ($i = 0; $i -lt $pathParts.Count; $i++) {
        $part = $pathParts[$i]
        
        # Check if this part contains a wildcard pattern
        $hasWildcard = $false
        foreach ($pattern in $WildcardPatterns) {
            if ($part -like "*$pattern*") {
                $hasWildcard = $true
                
                # Get parent path
                $parentPath = $resolvedPath
                if ([string]::IsNullOrEmpty($parentPath)) {
                    continue
                }
                
                # Find matching directory
                try {
                    $matchingDirs = Get-ChildItem -Path $parentPath -Directory -ErrorAction SilentlyContinue | 
                                    Where-Object { $_.Name -like "*$pattern*" } | 
                                    Select-Object -First 1
                    
                    if ($matchingDirs) {
                        $resolvedPath = Join-Path -Path $parentPath -ChildPath $matchingDirs.Name
                    } else {
                        return $null
                    }
                } catch {
                    return $null
                }
                break
            }
        }
        
        # If no wildcard, just append the part
        if (-not $hasWildcard) {
            if ([string]::IsNullOrEmpty($resolvedPath)) {
                $resolvedPath = $part
            } else {
                $resolvedPath = Join-Path -Path $resolvedPath -ChildPath $part
            }
        }
    }
    
    # Remove trailing \* if present
    $resolvedPath = $resolvedPath -replace '\\?\*+$', ''
    
    # Verify path exists
    if (Test-Path -Path $resolvedPath -PathType Container) {
        return $resolvedPath
    }
    
    return $null
}

# Function to create SFX archive
function Create-SFXArchive {
    param(
        [string]$SourcePath,
        [string]$OutputFile,
        [string]$ProfileName
    )
    
    Write-Host "──────────────────────────────────────────────────────────" -ForegroundColor DarkGray
    Write-Host "Processing: $ProfileName" -ForegroundColor Cyan
    Write-Host ""
    
    # Validate source path
    if ([string]::IsNullOrEmpty($SourcePath)) {
        Write-Host "  ✗ Source path not found" -ForegroundColor Red
        Write-Host ""
        return $false
    }
    
    if (-not (Test-Path -Path $SourcePath -PathType Container)) {
        Write-Host "  ✗ Source path not found" -ForegroundColor Red
        Write-Host "    Path: $SourcePath" -ForegroundColor DarkGray
        Write-Host ""
        return $false
    }
    
    Write-Host "  Source: $SourcePath" -ForegroundColor Gray
    Write-Host "  Output: $OutputFile" -ForegroundColor Gray
    
    # Check if output file exists and delete it
    if (Test-Path -Path $OutputFile -PathType Leaf) {
        Write-Host "  ⚠ Existing archive found - overwriting..." -ForegroundColor Yellow
        Remove-Item -Path $OutputFile -Force -ErrorAction SilentlyContinue
    }
    
    Write-Host ""
    
    # Get output directory and create temp archive path in same location (ABSOLUTE PATH)
    $outputDir = Split-Path -Path $OutputFile -Parent
    $outputDirAbsolute = (Resolve-Path -Path $outputDir).Path
    $tempArchive = Join-Path -Path $outputDirAbsolute -ChildPath ("temp_" + [Guid]::NewGuid().ToString() + ".7z")
    
    Write-Host "  Temp archive: $tempArchive" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Creating 7z archive..." -ForegroundColor Yellow
    Write-Host ""
    
    # Prepare source path with wildcard for 7z (ABSOLUTE PATH)
    $sourcePath7z = Join-Path -Path $SourcePath -ChildPath "*"
    
    # Create 7z archive - verbose mode (using absolute paths)
    $arguments = @(
        'a'
        '-t7z'
        "`"$tempArchive`""
        "`"$sourcePath7z`""
        '-mx=5'
    )
    
    $processInfo = New-Object System.Diagnostics.ProcessStartInfo
    $processInfo.FileName = $7zipPath
    $processInfo.Arguments = $arguments -join ' '
    $processInfo.UseShellExecute = $false
    $processInfo.CreateNoWindow = $false
    
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $processInfo
    
    try {
        $process.Start() | Out-Null
        $process.WaitForExit()
    } catch {
        Write-Host ""
        Write-Host "  ✗ Failed to start 7-Zip process" -ForegroundColor Red
        Write-Host ""
        return $false
    }
    
    Write-Host ""
    
    if ($process.ExitCode -ne 0) {
        Write-Host "  ✗ Archive creation failed (Exit code: $($process.ExitCode))" -ForegroundColor Red
        if (Test-Path -Path $tempArchive -PathType Leaf) { 
            Remove-Item -Path $tempArchive -Force -ErrorAction SilentlyContinue
        }
        Write-Host ""
        return $false
    }
    
    # Verify temp archive was created
    if (-not (Test-Path -Path $tempArchive -PathType Leaf)) {
        Write-Host "  ✗ Archive file not created" -ForegroundColor Red
        Write-Host ""
        return $false
    }
    
    # Convert to SFX
    Write-Host "  Converting to SFX..." -ForegroundColor Yellow
    
    $sfxModule = "C:\Program Files\7-Zip\7z.sfx"
    if (-not (Test-Path -Path $sfxModule -PathType Leaf)) {
        Write-Host "  ✗ SFX module not found at: $sfxModule" -ForegroundColor Red
        if (Test-Path -Path $tempArchive -PathType Leaf) { 
            Remove-Item -Path $tempArchive -Force -ErrorAction SilentlyContinue
        }
        Write-Host ""
        return $false
    }
    
    # Create SFX using copy command (binary mode)
    try {
        $cmdArgs = "/c copy /b `"$sfxModule`"+`"$tempArchive`" `"$OutputFile`" >nul"
        $result = Start-Process -FilePath "cmd.exe" -ArgumentList $cmdArgs -Wait -NoNewWindow -PassThru
        
        if ($result.ExitCode -eq 0 -and (Test-Path -Path $OutputFile -PathType Leaf)) {
            Write-Host "  ✓ SFX archive created successfully" -ForegroundColor Green
            $fileSize = [math]::Round((Get-Item -Path $OutputFile).Length / 1MB, 2)
            Write-Host "  Size: $fileSize MB" -ForegroundColor Gray
        } else {
            throw "Copy command failed"
        }
    } catch {
        Write-Host "  ✗ SFX creation failed: $_" -ForegroundColor Red
        if (Test-Path -Path $tempArchive -PathType Leaf) { 
            Remove-Item -Path $tempArchive -Force -ErrorAction SilentlyContinue
        }
        Write-Host ""
        return $false
    }
    
    # Cleanup temp archive
    if (Test-Path -Path $tempArchive -PathType Leaf) {
        Remove-Item -Path $tempArchive -Force -ErrorAction SilentlyContinue
        Write-Host "  ✓ Temporary files cleaned up" -ForegroundColor Gray
    }
    
    Write-Host ""
    return $true
}

# Process Firefox profiles
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  FIREFOX PROFILES" -ForegroundColor Cyan
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

$firefoxAppData = Find-ProfilePath -PathTemplate "%APPDATA%\Mozilla\Firefox\Profiles\*default-release*" -WildcardPatterns @("default-release")
$outputPath = Join-Path -Path $currentPath -ChildPath "Firefox\Firefox_AppData.exe"
Create-SFXArchive -SourcePath $firefoxAppData -OutputFile $outputPath -ProfileName "Firefox AppData"

$firefoxLocalAppData = Find-ProfilePath -PathTemplate "%LOCALAPPDATA%\Mozilla\Firefox\Profiles\*default-release*" -WildcardPatterns @("default-release")
$outputPath = Join-Path -Path $currentPath -ChildPath "Firefox\Firefox_LocalAppData.exe"
Create-SFXArchive -SourcePath $firefoxLocalAppData -OutputFile $outputPath -ProfileName "Firefox LocalAppData"

# Process Librewolf profiles
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  LIBREWOLF PROFILES" -ForegroundColor Cyan
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

$librewolfAppData = Find-ProfilePath -PathTemplate "%LOCALAPPDATA%\Packages\*LibreWolf*\LocalCache\Roaming\librewolf\Profiles\*default-default*" -WildcardPatterns @("LibreWolf", "default-default")
$outputPath = Join-Path -Path $currentPath -ChildPath "Librewolf\Librewolf_AppData.exe"
Create-SFXArchive -SourcePath $librewolfAppData -OutputFile $outputPath -ProfileName "Librewolf AppData"

$librewolfLocalAppData = Find-ProfilePath -PathTemplate "%LOCALAPPDATA%\Packages\*LibreWolf*\LocalCache\Local\librewolf\Profiles\*default-default*" -WildcardPatterns @("LibreWolf", "default-default")
$outputPath = Join-Path -Path $currentPath -ChildPath "Librewolf\Librewolf_LocalAppData.exe"
Create-SFXArchive -SourcePath $librewolfLocalAppData -OutputFile $outputPath -ProfileName "Librewolf LocalAppData"

# Process Brave profile
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  BRAVE PROFILE" -ForegroundColor Cyan
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

$braveAppData = [Environment]::ExpandEnvironmentVariables("%LOCALAPPDATA%\BraveSoftware\Brave-Browser\User Data")
$outputPath = Join-Path -Path $currentPath -ChildPath "Brave\Brave_AppData.exe"
Create-SFXArchive -SourcePath $braveAppData -OutputFile $outputPath -ProfileName "Brave AppData"

# Process Joplin profiles
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  JOPLIN PROFILES" -ForegroundColor Cyan
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

$joplinAppData = [Environment]::ExpandEnvironmentVariables("%USERPROFILE%\.config")
$outputPath = Join-Path -Path $currentPath -ChildPath "Joplin\Joplin_AppData.exe"
Create-SFXArchive -SourcePath $joplinAppData -OutputFile $outputPath -ProfileName "Joplin AppData"

$joplinConfig = [Environment]::ExpandEnvironmentVariables("%APPDATA%\Joplin")
$outputPath = Join-Path -Path $currentPath -ChildPath "Joplin\Joplin_Config.exe"
Create-SFXArchive -SourcePath $joplinConfig -OutputFile $outputPath -ProfileName "Joplin Config"

# Final summary
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  BACKUP COMPLETE" -ForegroundColor Cyan
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "All SFX archives have been created in:" -ForegroundColor Green
Write-Host "  $currentPath" -ForegroundColor Gray
Write-Host ""
Read-Host "Press Enter to exit"