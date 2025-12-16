$scriptPath = $PSScriptRoot
$taskName = "ResolutionSwitcher"
$pythonScript = Join-Path $scriptPath "display_switcher.py"

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Error: This script must be run as administrator" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as administrator'" -ForegroundColor Yellow
    exit 1
}

$pythonExe = $null
$pythonCommands = @('python', 'python3', 'py')

foreach ($cmd in $pythonCommands) {
    try {
        $pythonExe = (Get-Command $cmd -ErrorAction Stop).Source
        Write-Host "Python found: $pythonExe" -ForegroundColor Green
        break
    }
    catch {
        continue
    }
}

if (-not $pythonExe) {
    Write-Host "Error: Python not found in PATH" -ForegroundColor Red
    Write-Host "Install Python from https://www.python.org/downloads/" -ForegroundColor Yellow
    Write-Host "Or add Python to PATH manually" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path $pythonScript)) {
    Write-Host "Error: display_switcher.py not found in $scriptPath" -ForegroundColor Red
    exit 1
}

$action = New-ScheduledTaskAction -Execute $pythonExe -Argument $pythonScript -WorkingDirectory $scriptPath
$trigger = New-ScheduledTaskTrigger -AtLogOn
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable

try {
    $existingTask = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    if ($existingTask) {
        Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
        Write-Host "Existing task removed" -ForegroundColor Yellow
    }
    
    Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description "Auto-start display resolution switcher" -ErrorAction Stop
    Write-Host "Autostart configured successfully!" -ForegroundColor Green
    Write-Host "Script will run at login with administrator privileges" -ForegroundColor Green
}
catch {
    Write-Host "Error configuring autostart: $_" -ForegroundColor Red
    Write-Host "Access denied. Make sure you run this script as administrator" -ForegroundColor Yellow
    exit 1
}
