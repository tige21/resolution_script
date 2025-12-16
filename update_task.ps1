$scriptPath = $PSScriptRoot
$taskName = "ResolutionSwitcher"
$vbsScript = Join-Path $scriptPath "run_hidden.vbs"
$psScript = Join-Path $scriptPath "run_as_admin.ps1"

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Error: This script must be run as administrator" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as administrator'" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path $vbsScript)) {
    Write-Host "Error: run_hidden.vbs not found in $scriptPath" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $psScript)) {
    Write-Host "Error: run_as_admin.ps1 not found in $scriptPath" -ForegroundColor Red
    exit 1
}

Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host "Resolution Switcher - Setup Autostart" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host ""

$action = New-ScheduledTaskAction -Execute "wscript.exe" -Argument "`"$vbsScript`""

# Create trigger with 10 second delay to allow system to fully boot
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$trigger.Delay = "PT10S"  # 10 seconds delay

$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -RunLevel Highest -LogonType Interactive
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Hours 0) -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1)

try {
    $existingTask = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    if ($existingTask) {
        Write-Host "Removing existing task..." -ForegroundColor Yellow
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
    }

    Write-Host "Creating new task..." -ForegroundColor Cyan
    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description "Auto-start display resolution switcher with admin privileges (hidden)" -ErrorAction Stop

    Write-Host ""
    Write-Host "Task created successfully!" -ForegroundColor Green
    Write-Host "The script will run automatically at login with administrator privileges" -ForegroundColor Green
    Write-Host ""
    Write-Host "Starting the task now for testing..." -ForegroundColor Cyan
    Start-ScheduledTask -TaskName $taskName
    Start-Sleep -Seconds 3

    # Check if Python process is running
    $pythonProcess = Get-Process python -ErrorAction SilentlyContinue
    if ($pythonProcess) {
        Write-Host "Success! Python process is running (PID: $($pythonProcess.Id))" -ForegroundColor Green
        Write-Host "Hotkey Ctrl+Alt+\ is now active!" -ForegroundColor Green
    } else {
        Write-Host "Warning: Python process not detected. Check for errors." -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "=" * 60 -ForegroundColor Cyan
}
catch {
    Write-Host ""
    Write-Host "Error configuring task: $_" -ForegroundColor Red
    Write-Host "Make sure you run this script as administrator" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}
