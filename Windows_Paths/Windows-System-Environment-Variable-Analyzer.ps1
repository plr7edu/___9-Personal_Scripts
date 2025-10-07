# PATH Environment Variables Display Script
# Auto-elevates to admin and uses Windows Terminal if available

param([switch]$Elevated)

# Function to check if running as administrator
function Test-Admin {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Function to check if Windows Terminal is available
function Test-WindowsTerminal {
    try {
        $wtPath = Get-Command "wt.exe" -ErrorAction SilentlyContinue
        return $null -ne $wtPath
    }
    catch {
        return $false
    }
}

# Auto-elevation logic
if (-not $Elevated) {
    if (-not (Test-Admin)) {
        Write-Host "Requesting administrator privileges..." -ForegroundColor Yellow
        
        # Check if Windows Terminal is available
        if (Test-WindowsTerminal) {
            # Use Windows Terminal
            Start-Process "wt.exe" -ArgumentList "powershell.exe -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Elevated" -Verb RunAs
        } else {
            # Use regular PowerShell
            Start-Process PowerShell -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`" -Elevated" -Verb RunAs
        }
        exit
    }
}

# Clear the screen for clean output
Clear-Host

# Set console title
$Host.UI.RawUI.WindowTitle = "PATH Environment Variables Display"

# Function to display a header
function Write-Header {
    param([string]$Title, [string]$Color = "Cyan")
    
    $border = "=" * 80
    Write-Host $border -ForegroundColor $Color
    Write-Host $Title.PadLeft(($Title.Length + 80) / 2) -ForegroundColor $Color
    Write-Host $border -ForegroundColor $Color
    Write-Host ""
}

# Function to display PATH entries with numbering
function Show-PathEntries {
    param(
        [string[]]$PathEntries,
        [string]$Title,
        [string]$HeaderColor,
        [string]$NumberColor,
        [string]$PathColor
    )
    
    Write-Host $Title -ForegroundColor $HeaderColor -BackgroundColor Black
    Write-Host ("-" * $Title.Length) -ForegroundColor $HeaderColor
    Write-Host ""
    
    if ($PathEntries.Count -eq 0) {
        Write-Host "  No entries found" -ForegroundColor Red
    } else {
        for ($i = 0; $i -lt $PathEntries.Count; $i++) {
            $entry = $PathEntries[$i].Trim()
            if (-not [string]::IsNullOrWhiteSpace($entry)) {
                $number = "{0:D2}" -f ($i + 1)
                Write-Host "  [$number] " -ForegroundColor $NumberColor -NoNewline
                
                # Check if path exists
                if (Test-Path $entry -ErrorAction SilentlyContinue) {
                    Write-Host $entry -ForegroundColor $PathColor
                } else {
                    Write-Host $entry -ForegroundColor Red
                    Write-Host "        [Path does not exist]" -ForegroundColor DarkRed
                }
            }
        }
    }
    Write-Host ""
}

# Function to find duplicates between User and Machine paths
function Find-Duplicates {
    param([string[]]$UserPaths, [string[]]$MachinePaths)
    
    $duplicates = @()
    foreach ($userPath in $UserPaths) {
        $userPath = $userPath.Trim()
        if (-not [string]::IsNullOrWhiteSpace($userPath)) {
            foreach ($machinePath in $MachinePaths) {
                $machinePath = $machinePath.Trim()
                if ($userPath -eq $machinePath) {
                    $duplicates += $userPath
                }
            }
        }
    }
    return $duplicates
}

try {
    # Display main header
    Write-Header "PATH Environment Variables Analysis"
    
    # Get PATH variables
    Write-Host "Retrieving PATH environment variables..." -ForegroundColor Yellow
    Write-Host ""
    
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    
    # Split paths and filter empty entries
    $userPaths = if ($userPath) { $userPath -split ";" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } } else { @() }
    $machinePaths = if ($machinePath) { $machinePath -split ";" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } } else { @() }
    
    # Display User PATH
    Show-PathEntries -PathEntries $userPaths -Title "USER PATH ENTRIES ($($userPaths.Count) entries)" -HeaderColor "Green" -NumberColor "White" -PathColor "Gray"
    
    # Display Machine PATH  
    Show-PathEntries -PathEntries $machinePaths -Title "MACHINE PATH ENTRIES ($($machinePaths.Count) entries)" -HeaderColor "Blue" -NumberColor "White" -PathColor "Gray"
    
    # Find and display duplicates
    $duplicates = Find-Duplicates -UserPaths $userPaths -MachinePaths $machinePaths
    if ($duplicates.Count -gt 0) {
        Write-Host "DUPLICATE ENTRIES FOUND:" -ForegroundColor Red -BackgroundColor Yellow
        Write-Host "------------------------" -ForegroundColor Red
        Write-Host ""
        foreach ($duplicate in $duplicates) {
            Write-Host "  • $duplicate" -ForegroundColor Magenta
        }
        Write-Host ""
    }
    
    # Display summary
    Write-Host "SUMMARY:" -ForegroundColor Cyan -BackgroundColor Black
    Write-Host "--------" -ForegroundColor Cyan
    Write-Host "  User PATH entries    : " -ForegroundColor White -NoNewline
    Write-Host $userPaths.Count -ForegroundColor Green
    Write-Host "  Machine PATH entries : " -ForegroundColor White -NoNewline  
    Write-Host $machinePaths.Count -ForegroundColor Blue
    Write-Host "  Total unique entries : " -ForegroundColor White -NoNewline
    Write-Host (($userPaths + $machinePaths | Sort-Object -Unique).Count) -ForegroundColor Yellow
    Write-Host "  Duplicate entries    : " -ForegroundColor White -NoNewline
    Write-Host $duplicates.Count -ForegroundColor $(if ($duplicates.Count -gt 0) { "Red" } else { "Green" })
    Write-Host ""
    
    # Check for non-existent paths
    $nonExistentUser = $userPaths | Where-Object { -not (Test-Path $_ -ErrorAction SilentlyContinue) }
    $nonExistentMachine = $machinePaths | Where-Object { -not (Test-Path $_ -ErrorAction SilentlyContinue) }
    $totalNonExistent = $nonExistentUser.Count + $nonExistentMachine.Count
    
    Write-Host "  Non-existent paths   : " -ForegroundColor White -NoNewline
    Write-Host $totalNonExistent -ForegroundColor $(if ($totalNonExistent -gt 0) { "Red" } else { "Green" })
    
    if ($totalNonExistent -gt 0) {
        Write-Host ""
        Write-Host "NOTE: Paths in red color do not exist on this system" -ForegroundColor Red
    }
    
} catch {
    Write-Host "Error occurred: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "=" * 80 -ForegroundColor Cyan
Write-Host "Press any key to exit..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")