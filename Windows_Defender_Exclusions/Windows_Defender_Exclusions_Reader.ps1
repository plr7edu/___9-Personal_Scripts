# Windows Defender Exclusions Viewer - Single Session Version
# Must be run as Administrator from Windows Terminal

# Check if running as administrator
function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Main execution
Clear-Host

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "    Windows Defender Exclusions Reader      " -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Check for admin rights
if (-NOT (Test-Administrator)) {
    Write-Host "❌ ADMINISTRATOR PRIVILEGES REQUIRED" -ForegroundColor Red
    Write-Host "=======================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "This script requires administrator privileges to read Windows Defender exclusions." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "To run this script properly:" -ForegroundColor Cyan
    Write-Host "1. Close this window" -ForegroundColor White
    Write-Host "2. Right-click on Windows Terminal" -ForegroundColor White
    Write-Host "3. Select 'Run as administrator'" -ForegroundColor White
    Write-Host "4. Navigate to the script location and run it again" -ForegroundColor White
    Write-Host ""
    Write-Host "Alternative method:" -ForegroundColor Cyan
    Write-Host "1. Press Win+X" -ForegroundColor White
    Write-Host "2. Select 'Windows Terminal (Admin)'" -ForegroundColor White
    Write-Host "3. Run the script from the elevated terminal" -ForegroundColor White
    Write-Host ""
    Write-Host "Current Status: Not Administrator" -ForegroundColor Red
    Write-Host ""
    Write-Host "Press any key to exit..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit
}

# Script running with admin privileges
Write-Host "Running in: Windows Terminal (Administrator)" -ForegroundColor Green
Write-Host "Admin Rights: ✓ Confirmed" -ForegroundColor Green
Write-Host ""

try {
    # Get Windows Defender preferences
    Write-Host "Retrieving Windows Defender exclusions..." -ForegroundColor Cyan
    $defenderPrefs = Get-MpPreference -ErrorAction Stop
    Write-Host "✓ Successfully retrieved exclusion data" -ForegroundColor Green
    Write-Host ""
    
    # Display Path Exclusions
    Write-Host "📁 PATH EXCLUSIONS:" -ForegroundColor Yellow
    Write-Host "===================" -ForegroundColor Yellow
    if ($defenderPrefs.ExclusionPath -and $defenderPrefs.ExclusionPath.Count -gt 0) {
        foreach ($path in $defenderPrefs.ExclusionPath) {
            Write-Host "  • $path" -ForegroundColor White
        }
        Write-Host "  Total Path Exclusions: $($defenderPrefs.ExclusionPath.Count)" -ForegroundColor Gray
    } else {
        Write-Host "  No path exclusions configured." -ForegroundColor Gray
    }
    Write-Host ""
    
    # Display Extension Exclusions
    Write-Host "📄 EXTENSION EXCLUSIONS:" -ForegroundColor Yellow
    Write-Host "========================" -ForegroundColor Yellow
    if ($defenderPrefs.ExclusionExtension -and $defenderPrefs.ExclusionExtension.Count -gt 0) {
        foreach ($ext in $defenderPrefs.ExclusionExtension) {
            Write-Host "  • .$ext" -ForegroundColor White
        }
        Write-Host "  Total Extension Exclusions: $($defenderPrefs.ExclusionExtension.Count)" -ForegroundColor Gray
    } else {
        Write-Host "  No extension exclusions configured." -ForegroundColor Gray
    }
    Write-Host ""
    
    # Display Process Exclusions
    Write-Host "⚙️ PROCESS EXCLUSIONS:" -ForegroundColor Yellow
    Write-Host "=====================" -ForegroundColor Yellow
    if ($defenderPrefs.ExclusionProcess -and $defenderPrefs.ExclusionProcess.Count -gt 0) {
        foreach ($process in $defenderPrefs.ExclusionProcess) {
            Write-Host "  • $process" -ForegroundColor White
        }
        Write-Host "  Total Process Exclusions: $($defenderPrefs.ExclusionProcess.Count)" -ForegroundColor Gray
    } else {
        Write-Host "  No process exclusions configured." -ForegroundColor Gray
    }
    Write-Host ""
    
    # Display IP Address Exclusions
    Write-Host "🌐 IP ADDRESS EXCLUSIONS:" -ForegroundColor Yellow
    Write-Host "=========================" -ForegroundColor Yellow
    if ($defenderPrefs.ExclusionIpAddress -and $defenderPrefs.ExclusionIpAddress.Count -gt 0) {
        foreach ($ip in $defenderPrefs.ExclusionIpAddress) {
            Write-Host "  • $ip" -ForegroundColor White
        }
        Write-Host "  Total IP Address Exclusions: $($defenderPrefs.ExclusionIpAddress.Count)" -ForegroundColor Gray
    } else {
        Write-Host "  No IP address exclusions configured." -ForegroundColor Gray
    }
    Write-Host ""
    
    # Summary
    $totalExclusions = 0
    $totalExclusions += if ($defenderPrefs.ExclusionPath) { $defenderPrefs.ExclusionPath.Count } else { 0 }
    $totalExclusions += if ($defenderPrefs.ExclusionExtension) { $defenderPrefs.ExclusionExtension.Count } else { 0 }
    $totalExclusions += if ($defenderPrefs.ExclusionProcess) { $defenderPrefs.ExclusionProcess.Count } else { 0 }
    $totalExclusions += if ($defenderPrefs.ExclusionIpAddress) { $defenderPrefs.ExclusionIpAddress.Count } else { 0 }
    
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "📊 SUMMARY REPORT" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "Total Exclusions: $totalExclusions" -ForegroundColor Green
    Write-Host "Scan completed successfully ✓" -ForegroundColor Green
    Write-Host "============================================" -ForegroundColor Cyan
    
} catch {
    Write-Host "❌ ERROR RETRIEVING WINDOWS DEFENDER EXCLUSIONS" -ForegroundColor Red
    Write-Host "================================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Error Details:" -ForegroundColor Yellow
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    Write-Host "Possible Causes:" -ForegroundColor Yellow
    Write-Host "• Windows Defender is not available on this system" -ForegroundColor White
    Write-Host "• Third-party antivirus software is being used instead" -ForegroundColor White
    Write-Host "• Windows Defender service is disabled" -ForegroundColor White
    Write-Host "• Insufficient permissions (run as Administrator)" -ForegroundColor White
    Write-Host "• Group Policy restrictions" -ForegroundColor White
    Write-Host ""
}

Write-Host ""
Write-Host "Press any key to exit..." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")